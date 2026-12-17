"""새 SQLite 메모리 DB에서 제출 SQL과 결과 표를 대조한다. 외부 패키지 불필요."""

from contextlib import closing
from pathlib import Path
import re
import sqlite3

ROOT = Path(__file__).resolve().parent


def read(name):
    return (ROOT / name).read_text(encoding="utf-8")


def check(label, actual, expected):
    if actual != expected:
        raise SystemExit(f"{label} 불일치\n기대값 {expected}\n실제값 {actual}")


def snapshot(db):
    return {name: db.execute(f"SELECT * FROM {name} ORDER BY id").fetchall()
            for name in ("customer", "menu", "orders", "order_item")}


def check_schema(db):
    check("FK 활성화", db.execute("PRAGMA foreign_keys").fetchone(), (1,))
    initial = snapshot(db)
    check("초기 행 수", [len(rows) for rows in initial.values()], [12, 12, 15, 24])
    for name in initial:
        keys = [row[1] for row in db.execute(f"PRAGMA table_info({name})") if row[5]]
        check(name, keys, ["id"])

    # 각 입력에서 제약조건 하나만 위반하고, 오류 종류까지 확인한다.
    tests = [
        ("FOREIGN KEY", "INSERT INTO orders VALUES (16,999,'2026-12-17','PREPARING')"),
        ("FOREIGN KEY", "INSERT INTO order_item VALUES (25,999,1,1,4000)"),
        ("FOREIGN KEY", "INSERT INTO order_item VALUES (26,1,999,1,4000)"),
        ("NOT NULL", "UPDATE customer SET name=NULL WHERE id=1"),
        ("UNIQUE", "UPDATE customer SET phone=(SELECT phone FROM customer WHERE id=1) WHERE id=2"),
        ("CHECK", "UPDATE order_item SET quantity=0 WHERE id=1"),
    ]
    db.execute("BEGIN")
    for kind, sql in tests:
        try:
            db.execute(sql)
        except sqlite3.IntegrityError as error:
            if not str(error).startswith(kind + " constraint failed"):
                raise
        else:
            raise SystemExit(f"잘못된 입력이 허용됨 {sql}")
    check("거부 후 데이터", snapshot(db), initial)
    db.execute("INSERT INTO orders VALUES (16,1,'2026-12-17','PREPARING')")
    db.execute("INSERT INTO order_item VALUES (25,16,1,1,4000)")
    check("정상 입력", db.execute("SELECT COUNT(*) FROM order_item WHERE order_id=16").fetchone(), (1,))
    db.rollback()
    check("롤백", snapshot(db), initial)
    print("PK 4개, 초기 12/12/15/24행, FK 3건 및 NOT NULL·UNIQUE·CHECK 차단, 정상 입력과 복원 확인")


def tables_in_capture():
    # SQLite CLI 버전별 한글 표시 폭 차이를 무시하고 열 이름과 각 셀을 읽는다.
    tables = []
    for line in read("results/queries.txt").splitlines():
        if line.startswith("┌"):
            tables.append([])
        elif line.startswith("│"):
            tables[-1].append([cell.strip() for cell in line[1:-1].split("│")])
    return tables


def check_queries(db):
    expected = snapshot(db)
    alternative = db.execute("""
        SELECT m.id, m.name FROM menu AS m
        WHERE NOT EXISTS (SELECT 1 FROM order_item AS i WHERE i.menu_id = m.id)
        ORDER BY m.id
    """).fetchall()
    captured = tables_in_capture()
    check("결과 표 개수", len(captured), 17)
    output = []
    sql = ""
    source = read("03_queries.sql")
    check("문항 번호", re.findall(r"^-- (Q\d+)\.", source, re.M),
          [f"Q{i:02d}" for i in range(1, 16)])
    for line in source.splitlines(keepends=True):
        if line.lstrip().startswith("--"):
            continue
        sql += line
        if not sqlite3.complete_statement(sql):
            continue
        cursor = db.execute(sql)
        sql = ""
        if cursor.description:
            header = [col[0] for col in cursor.description]
            rows = [["NULL" if value is None else str(value) for value in row] for row in cursor]
            output.append([header] + rows)
            if len(output) > len(captured):
                raise SystemExit("기록보다 많은 결과 표가 출력됨")
            check(f"결과 표 {len(output)}", output[-1], captured[len(output) - 1])
    check("미실행 SQL", sql.strip(), "")
    check("실행 결과 표 개수", len(output), len(captured))
    print("Q01~Q15 결과 표 17개 일치 (열 이름, 값, 행 순서)")

    # 전후 조회에 보이지 않는 다른 행도 바뀌지 않았는지 검사한다.
    expected["orders"].remove((14, 2, "2026-12-17", "PREPARING"))
    expected["orders"].append((14, 2, "2026-12-17", "COMPLETED"))
    expected["orders"].sort()
    expected["order_item"].remove((9, 5, 9, 1, 6000))
    check("수정·삭제 범위", snapshot(db), expected)
    columns = db.execute("PRAGMA index_info(idx_orders_customer_id)").fetchall()
    check("인덱스 열", [row[2] for row in columns], ["customer_id"])
    check("FK 위반", db.execute("PRAGMA foreign_key_check").fetchall(), [])
    check("무결성", db.execute("PRAGMA integrity_check").fetchall(), [("ok",)])
    print("주문 14번만 변경, 상세 9번만 삭제, customer_id 인덱스 확인, FK 위반 0건, 무결성 ok")

    check("Q08과 NOT EXISTS", [[str(i), name] for i, name in alternative], output[7][1:])
    print("Q08과 NOT EXISTS 결과 일치", alternative)


if __name__ == "__main__":
    print("SQLite", sqlite3.sqlite_version)
    with closing(sqlite3.connect(":memory:")) as connection:
        connection.executescript(read("01_schema.sql"))
        connection.executescript(read("02_seed.sql"))
        check_schema(connection)
        check_queries(connection)

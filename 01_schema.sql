-- SQLite 전용 설정. 새로 접속할 때마다 외래 키 검사를 켠다.
PRAGMA foreign_keys = ON;

BEGIN;

-- 고객 한 명당 한 줄. 전화번호는 앞자리 0과 하이픈을 유지한다.
CREATE TABLE customer (
    id        INTEGER PRIMARY KEY,
    name      TEXT NOT NULL,
    phone     TEXT NOT NULL UNIQUE,
    grade     TEXT NOT NULL DEFAULT 'NORMAL' CHECK (grade IN ('NORMAL', 'VIP')),
    joined_at DATE NOT NULL
);

-- 메뉴 한 종류당 한 줄. 가격은 원 단위, 판매 가능은 1, 품절은 0이다.
CREATE TABLE menu (
    id           INTEGER PRIMARY KEY,
    name         TEXT NOT NULL UNIQUE,
    category     TEXT NOT NULL,
    price        INTEGER NOT NULL CHECK (price >= 0),
    is_available INTEGER NOT NULL DEFAULT 1 CHECK (is_available IN (0, 1))
);

-- 영수증 한 장당 한 줄. 같은 고객 번호가 여러 주문에 등장할 수 있다.
CREATE TABLE orders (
    id          INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(id),
    order_date  DATE NOT NULL,
    status      TEXT NOT NULL CHECK (status IN ('PREPARING', 'COMPLETED', 'CANCELLED'))
);

-- 영수증 안의 품목 한 줄. 메뉴판 가격이 바뀌어도 주문 당시 단가를 보존한다.
CREATE TABLE order_item (
    id         INTEGER PRIMARY KEY,
    order_id   INTEGER NOT NULL REFERENCES orders(id),
    menu_id    INTEGER NOT NULL REFERENCES menu(id),
    quantity   INTEGER NOT NULL CHECK (quantity > 0),
    unit_price INTEGER NOT NULL CHECK (unit_price >= 0)
);

COMMIT;

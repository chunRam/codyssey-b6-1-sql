# B6-1 · 카페 주문 데이터베이스

[Codyssey](https://github.com/chunRam/codyssey) / AI·SW 기초 / B6-1

**SQLite · JOIN · 집계 · 인덱스**

고객 12명과 메뉴 12개, 주문 15건, 주문 상세 24건으로 카페의 주문 흐름을 모델링했습니다. 주문 당시의 단가를 상세 테이블에 저장해 메뉴 가격이 바뀌어도 과거 매출을 계산할 수 있습니다.

## 실행 방법

SQLite CLI에서 아래 순서대로 실행합니다. Q13과 Q14는 데이터를 변경하므로 매번 새로운 메모리 데이터베이스를 사용합니다.

```bash
sqlite3 -bail -header -column :memory: <<'SQL'
.read 01_schema.sql
.read 02_seed.sql
.read 03_queries.sql
SQL
```

## 파일과 검증 결과

| 파일 | 확인할 내용 |
| --- | --- |
| [테이블 정의](01_schema.sql) | 고객, 메뉴, 주문, 주문 상세 간 연결과 데이터 제약조건 |
| [예제 데이터](02_seed.sql) | 주문 이력이 없는 고객과 판매되지 않은 메뉴를 포함한 테스트 데이터 |
| [쿼리 15개](03_queries.sql) | 기본 조회, 조인, 집계, 서브쿼리, 수정, 삭제, 인덱스 생성 |
| [데이터 점검](results/checks.txt) | 기본 키, 외래 키 설정, 초기 행 수 |
| [쿼리 실행 결과](results/queries.txt) | Q01부터 Q15까지의 질의와 출력 |

Q07은 주문이 없는 고객을 포함하고, Q11은 완료된 주문만 집계해 매출 상위 메뉴 다섯 개를 구합니다.

---

← [B5-2 Mini Git](https://github.com/chunRam/codyssey-b5-2-mini-git)　·　[전체 미션](https://github.com/chunRam/codyssey)　·　[B6-2 게시판 웹 서비스](https://github.com/chunRam/codyssey-b6-2-fastapi-crud) →

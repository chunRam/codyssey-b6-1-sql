# B6-1 · 카페 주문 데이터베이스

고객, 메뉴, 주문, 주문 상세를 네 테이블에 저장합니다. SQL 15개로 판매 순위와 주문 내역을 조회하고 주문 상태 변경과 삭제 결과를 확인합니다.

## 실행 방법

SQLite가 설치된 Mac에서 SQL 파일 세 개가 있는 폴더로 이동한 뒤 아래 명령 전체를 터미널에 붙여넣으세요.

```bash
sqlite3 -bail :memory: <<'SQL'
.headers on
.mode box
.read 01_schema.sql
.read 02_seed.sql
.read 03_queries.sql
SQL
```

마지막 표에서 `idx_orders_customer_id`를 확인합니다. 메모리 DB는 종료하면 사라집니다. `python3 verify.py`로 [저장된 결과표 17개](results/queries.txt)와 대조할 수 있습니다.

1~5번은 [스키마](01_schema.sql) · [샘플 데이터](02_seed.sql) · [쿼리](03_queries.sql)를 보여 주세요. 6~15번은 [관계도](results/erd.svg)와 [쿼리별 예상값](GUIDE.md)을 보며 설명하세요.

## 평가 문항별 바로가기

| 평가 문항 | 하이퍼링크 |
|---|---|
| 1. 테이블과 PK | [실행 근거](REVIEW.md#q1) |
| 2. FK와 참조 차단 | [실행 근거](REVIEW.md#q2) |
| 3. 데이터 수 | [실행 근거](REVIEW.md#q3) |
| 4. 쿼리 구성 | [실행 근거](REVIEW.md#q4) |
| 5. 결과 첨부 | [실행 근거](REVIEW.md#q5) |
| 6. 테이블을 나눈 이유 | [답변](REVIEW.md#q6) |
| 7. 세 가지 1:N 관계 | [답변](REVIEW.md#q7) |
| 8. 타입과 제약조건 | [답변](REVIEW.md#q8) |
| 9. 인덱스 선택 | [답변](REVIEW.md#q9) |
| 10. 엑셀과 DB 비교 | [답변](REVIEW.md#q10) |
| 11. PK와 FK 구분 | [답변](REVIEW.md#q11) |
| 12. INNER JOIN과 LEFT JOIN | [답변](REVIEW.md#q12) |
| 13. GROUP BY와 집계 함수 | [답변](REVIEW.md#q13) |
| 14. Q11을 단계별로 설명하기 | [답변](REVIEW.md#q14) |
| 15. 어려웠던 점과 해결 방법을 말하는 연습 | [답변](REVIEW.md#q15) |

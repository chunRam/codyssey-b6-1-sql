-- SQLite 전용 설정. 이 연결에서도 외래 키를 검사한다.
PRAGMA foreign_keys = ON;

-- 기본 조회 Q01~Q04 | 조인 Q05~Q08 | 집계 Q09~Q11
-- 서브쿼리 Q12 | 수정·삭제 Q13~Q14 | 인덱스 Q15
-- Q13~Q15의 확인용 조회는 15개에 포함하지 않는다.
-- 처음부터 다시 실습하려면 새 메모리 DB에 파일 3개를 번호순으로 실행한다.

-- Q01. 현재 판매 중인 메뉴를 가격이 낮은 순으로 보여 준다.
SELECT id, name, price
FROM menu
WHERE is_available = 1
ORDER BY price, id;

-- Q02. 이름에 '라떼'가 들어가는 메뉴를 찾는다.
SELECT id, name, category, price
FROM menu
WHERE name LIKE '%라떼%'
ORDER BY id;

-- Q03. 2026년 12월 1일부터 접수한 주문을 최신순으로 보여 준다.
SELECT id, customer_id, order_date, status
FROM orders
WHERE order_date >= '2026-12-01'
ORDER BY order_date DESC, id DESC;

-- Q04. 품절 여부와 관계없이 메뉴판에서 가장 비싼 메뉴 세 가지를 찾는다.
SELECT id, name, price
FROM menu
ORDER BY price DESC, id
LIMIT 3;

-- Q05. 주문한 적이 있는 고객과 해당 고객의 주문을 보여 준다.
SELECT c.id AS customer_id, c.name, o.id AS order_id, o.order_date, o.status
FROM customer AS c
INNER JOIN orders AS o ON o.customer_id = c.id
ORDER BY c.id, o.id;

-- Q06. 영수증마다 고객 이름, 주문일, 메뉴 이름, 수량, 당시 단가와 품목 금액을 보여 준다.
SELECT o.id AS order_id, c.name AS customer_name, o.order_date, o.status,
       m.name AS menu_name, i.quantity, i.unit_price,
       i.quantity * i.unit_price AS line_total
FROM orders AS o
INNER JOIN customer AS c ON c.id = o.customer_id
INNER JOIN order_item AS i ON i.order_id = o.id
INNER JOIN menu AS m ON m.id = i.menu_id
ORDER BY o.id, i.id;

-- Q07. 주문이 없는 고객도 포함해 전체 고객의 주문 이력을 보여 준다.
SELECT c.id AS customer_id, c.name, o.id AS order_id, o.order_date, o.status
FROM customer AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
ORDER BY c.id, o.id;

-- Q08. 주문 상세에 한 번도 등장하지 않은 메뉴를 찾는다.
SELECT m.id, m.name
FROM menu AS m
LEFT JOIN order_item AS i ON i.menu_id = m.id
WHERE i.id IS NULL
ORDER BY m.id;

-- Q09. 주문 상태별로 영수증이 몇 장인지 센다.
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status
ORDER BY status;

-- Q10. 메뉴 분류별로 메뉴 수와 현재 평균 가격을 구한다.
SELECT category, COUNT(*) AS menu_count, AVG(price) AS average_price
FROM menu
GROUP BY category
ORDER BY category;

-- Q11. 완료된 주문에서 매출 상위 5개 메뉴의 주문 건수, 판매 수량, 매출을 구한다.
SELECT m.name, COUNT(DISTINCT o.id) AS order_count,
       SUM(i.quantity) AS units_sold,
       SUM(i.quantity * i.unit_price) AS revenue
FROM orders AS o
INNER JOIN order_item AS i ON i.order_id = o.id
INNER JOIN menu AS m ON m.id = i.menu_id
WHERE o.status = 'COMPLETED'
GROUP BY m.id, m.name
ORDER BY revenue DESC, m.id
LIMIT 5;

-- Q12. 전체 메뉴의 평균 가격보다 비싼 메뉴를 찾는다.
SELECT id, name, price
FROM menu
WHERE price > (SELECT AVG(price) FROM menu)
ORDER BY price DESC, id;

-- Q13. 준비 중인 14번 주문을 완료 처리한다.
SELECT id, status AS before_update FROM orders WHERE id = 14;

UPDATE orders
SET status = 'COMPLETED'
WHERE id = 14 AND status = 'PREPARING';

SELECT id, status AS after_update FROM orders WHERE id = 14;

-- Q14. 취소된 5번 주문의 두 품목 중 상세 번호 9번만 삭제한다.
SELECT id, order_id, menu_id FROM order_item WHERE order_id = 5 ORDER BY id;

DELETE FROM order_item
WHERE id = 9 AND order_id = 5
  AND EXISTS (SELECT 1 FROM orders WHERE id = 5 AND status = 'CANCELLED');

SELECT id, order_id, menu_id FROM order_item WHERE order_id = 5 ORDER BY id;

-- Q15. 주문 테이블의 고객 번호에 인덱스를 만든다.
-- Q05와 Q07처럼 고객별 주문을 찾을 때 customer_id로 해당 주문을 빠르게 찾기 위해 사용한다.
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);

-- SQLite 전용 명령으로 생성한 인덱스의 이름을 확인한다.
PRAGMA index_list(orders);

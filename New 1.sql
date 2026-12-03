--Requirements
--1. Accept ORDER_ID as an input parameter.
--2. Check whether the order exists.
--3. Check whether the order is already processed.
--4. Fetch all products associated with the order.
--5. Check the available stock for each product.
--6. If sufficient stock is available, reduce the stock quantity.
--7. If any product has insufficient stock, cancel the entire stock update using ROLLBACK.
--8. Update the order status to PROCESSED after successful processing.
--Test Cases
--Test Case 1: Order 1001
--Expected: Both product stocks should decrease.
--
--Test Case 2: Create an order containing 100 laptops when only 10 are available.
--Expected: No product stock should be reduced.
--
--Test Case 3: Execute the same order again.
--Expected: Display ORDER ALREADY PROCESSED.

-----------------------------------------------------------------------------------------------------------
SELECT * FROM 
RETAIL_CUSTOMERS;
SELECT * FROM 
PRODUCT_MASTER;
SELECT * FROM 
ORDER_MASTER;
SELECT * FROM 
ORDER_DETAILS;

----------------INTO CNT_ORDER,CNT_STATUS-----------------------------------------------------------

CREATE OR REPLACE PROCEDURE UPDATE_STOCK (OR_ID IN NUMER) AS 
CNT_ORDER NUMBER;
CNT_STATUS NUMBER;
ORI_ID NUMBER;
QUN NUMBER;
CHECK_QN NUMBER;
BEGIN
SELECT COUNT(*) INTO CNT_ORDER FROM ORDER_MASTER WHERE ORDER_ID= OR_ID ;
SELECT COUNT(*) INTO CNT_STATUS FROM ORDER_MASTER WHERE  ORDER_ID= OR_ID AND ORDER_STATUS='PROCESSING';

IF CNT_ORDER=0 THEN
DBMS_OUTPUT.PUT_LINE('ORDER NOT FOUND');
RETURN;
END IF;
IF CNT_ORDER =0 THEN
DBMS_OUTPUT.PUT_LINE('ORDER IS ALREADY IN PROCESSING');
RETURN;
END IF;

--2. Check whether the order exists.
--3. Check whether the order is already processed.
-----------------------------------------------------
--4. Fetch all products associated with the order.


SELECT PRODUCT_ID, QUANTITY  INTO PRO_ID ,QUN  FROM  ORDER_DETAILS  WHERE ORDER_ID =OR_ID;

--5. Check the available stock for each product.

SELECT COUNT(*) INTO CHECK_QN 
FROM (
SELECT M.PRODUCT_ID, M.STOCK_QUANTITY,D.PRODUCT_ID,D.QUANTITY
 FROM  PRODUCT_MASTER M
 JOIN ORDER_DETAILS D

 ON D.PRODUCT_ID=M.PRODUCT_ID 

  WHERE ORDER_ID =1001 AND STOCK_QUANTITY <QUANTITY);
  
  IF CHECK_QN <0 THEN

  DBMS_OUTPUT.PUT_LINE('INSUFFICIENT STOCK');
  RETURN;
  END IF;
  
IF CHECK_QN <> 0 THEN
  FOR J IN (SELECT PRODUCT_ID, QUANTITY  FROM  ORDER_DETAILS  WHERE ORDER_ID =OR_ID)LOOP


UPDATE PRODUCT_MASTER SET STOCK_QUANTITY =STOCK_QUANTITY-J.QUN 
WHERE PRODUCT_ID =J.PRO_ID;
END LOOP;

END IF;
END;

/
























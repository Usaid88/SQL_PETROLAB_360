create database Petrolab_360;
select * from client_info;
show tables;
select * from test_req;
-- How long a client with us ?
select client_id, registration_date, timestampdiff(year, registration_date, curdate()) as Total_Years 
from client_info order by Total_years desc;
-- who is the most recent client ?
select client_id, registration_date, timestampdiff(year, registration_date, curdate()) as Total_Years 
from client_info where registration_date is not null order by Total_years asc limit 1;
SELECT COUNT(*)                                   AS total_rows,
       COUNT(registration_date)                   AS not_null_dates,
       SUM(registration_date IS NULL)             AS null_dates,
       SUM(registration_date < '1900-01-01')      AS zero_or_invalid_dates
FROM client_info;

SELECT client_id, registration_date,
       TIMESTAMPDIFF(YEAR, registration_date, CURDATE()) AS Total_Years
FROM client_info
ORDER BY registration_date
LIMIT 1;
select * from invoice;
-- Check which client is remaing for payment also the payment amount
select client_id, total_amount_pkr as DUES, invoice_number as Invoice_no
 from invoice where payment_status = 'overdue' order by client_id asc;
-- check which client pay with cheque ?
select client_id, total_amount_pkr as Payment, invoice_number as Invoice_no, payment_method
 from invoice where payment_method = 'cheque' order by client_id asc;
 -- check how many clients use bank transfer
SELECT COUNT(DISTINCT client_id) AS clients_using_bank_transfer
FROM invoice
WHERE payment_method = 'Bank Transfer';
-- Number of bank-transfer invoices per client --
SELECT client_info.client_id,
       client_info.client_name,
       sample_info.product_type,
       COUNT(invoice.invoice_id) AS bank_transfer_invoices
FROM client_info 
left join invoice ON invoice.client_id = client_info.client_id
right join sample_info on sample_info.client_id = client_info.client_id
WHERE invoice.payment_method = 'bank transfer'
GROUP BY client_info.client_id, client_info.client_name, sample_info.product_type
ORDER BY bank_transfer_invoices DESC, client_info.client_name;
-- number each client's invoices 
SELECT client_id, invoice_number, invoice_date, total_amount_pkr,
       ROW_NUMBER() OVER (PARTITION BY client_id ORDER BY invoice_date, invoice_id) AS invoice_no
FROM invoice
ORDER BY invoice_no desc;
-- which client gave company a larger no of samples
SELECT client_info.client_name,
       client_info.city,
       COUNT(sample_info.sample_id) AS total_samples,
       RANK() OVER (ORDER BY COUNT(sample_info.sample_id) DESC) AS sample_NO
FROM client_info 
LEFT JOIN sample_info ON sample_info.client_id = client_info.client_id
GROUP BY client_info.client_id, client_info.client_name, client_info.city
ORDER BY sample_NO, client_info.client_name;
 
SELECT client_info.client_name,
       client_info.city,
       COUNT(sample_info.sample_id) AS total_samples,
       dense_rank() OVER (ORDER BY COUNT(sample_info.sample_id) DESC) AS sample_NO
FROM client_info 
LEFT JOIN sample_info ON sample_info.client_id = client_info.client_id
GROUP BY client_info.client_id, client_info.client_name, client_info.city
ORDER BY sample_NO, client_info.client_name;
SELECT
    payment_method,
    COUNT(invoice_id) AS Total_Invoices
FROM invoice
GROUP BY payment_method
ORDER BY Total_Invoices DESC;
-- client with unpaid dues having amount <59000
SELECT
    client_id,
    COUNT(invoice_id) AS Pending_Invoices,
    SUM(total_amount_pkr) AS Outstanding_Amount

FROM invoice
WHERE payment_status IN ('Overdue', 'Unpaid')
GROUP BY client_id, invoice_id 
HAVING SUM(total_amount_pkr) < 59000
ORDER BY Outstanding_Amount DESC;
-- Want to see clients comments use inner join
SELECT
    client_info.client_id,
    client_info.client_name,
    test_result.remarks
FROM client_info
INNER JOIN test_result
    ON client_info.client_id = test_result.client_id;
    -- Retrieving last two month data from invoice or the top 3 amount
select * from   invoice
where timestampdiff(month, payment_date, curdate()) < 2 or 
total_amount_pkr IN (
       SELECT total_amount_pkr
       FROM (
           SELECT total_amount_pkr
           FROM invoice
           ORDER BY total_amount_pkr DESC
           LIMIT 3
       ) AS top_amounts
   )
ORDER BY total_amount_pkr DESC;
  -- Define the payment method by and, or function --
  SELECT *
FROM invoice
WHERE payment_status = 'paid'
AND (
    payment_method = 'Cheque'
    OR payment_method = 'Bank Transfer'
);
    
    
    
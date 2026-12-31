-- List the raw CSV tables available in the data/ folder
SELECT
    filename,
    size
FROM read_blob('data/*.csv')
ORDER BY filename;

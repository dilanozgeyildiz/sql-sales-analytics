# SQL Sales Analytics

A relational sales database (4 tables) analysed mainly with SQL.

**Note:** The data is synthetic (generated in `run.py`), including deliberately injected quality problems.

## Business questions
- How does monthly revenue develop? (LAG, rolling and running windows)
- Which products earn the most margin in each category? (DENSE_RANK)
- Which products drive most of the revenue? (ABC analysis)
- Which regular customers have gone quiet? (LAG per customer)
- How reliable is delivery by country?
- What is the daily revenue trend? (recursive CTE, moving average)

## Files
- `01_schema.sql`: tables, keys, indexes
- `02_quality_and_views.sql`: data quality checks and a clean view
- `03_analysis.sql`: analysis queries
- `run.py`: generates data, runs the SQL, saves `result_*.csv`

## Run
    pip install pandas numpy
    python run.py

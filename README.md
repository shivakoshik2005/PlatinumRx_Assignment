# Data Analyst Assignment

## Overview
This repository showcases data analysis skills through:
- **Python utility functions** for string/time manipulation.
- **SQL analytical queries** on clinic sales and hotel booking datasets using SQLite.
- **Excel spreadsheet** for ticket management system analysis.
https://docs.google.com/spreadsheets/d/11Xvkn8BySN1JF51bIfvWh-RTP9dht_YwbiNnQBEykJY/edit?usp=sharing


Perfect for demonstrating data processing, querying, and visualization basics.

## Project Structure
```
Data_Analyst_Assignment/
├── README.md              # This file
├── Python/
│   ├── one                # Minutes to hours:minutes converter
│   └── two                # Remove duplicate characters from string
├── SQL/
│   ├── clinic.sql         # Clinic sales analysis (schema + 5 queries)
│   └── hotel.sql          # Hotel bookings analysis (schema + 5 queries)
└── Spreadsheets/
    └── Ticket Management System.xlsx  # Excel for ticket data management/analysis
```

## Python Utilities

### `Python/one` - Minutes Converter
Converts total minutes to \"X hrs Y minutes\" format.

**Code**:
```python
def convert_minutes(total_minutes):
    hours = total_minutes // 60
    minutes = total_minutes % 60
    return f\"{hours} hrs {minutes} minutes\"

print(convert_minutes(130))  # Output: 2 hrs 10 minutes
```

**Run**: `python Python/one`  
**Expected Output**: `2 hrs 10 minutes`

### `Python/two` - Remove Duplicates
Removes consecutive duplicate characters from a string.

**Code**:
```python
def remove_duplicates(input_str):
    result = \"\"
    for char in input_str:
        if char not in result:
            result += char
    return result

print(remove_duplicates(\"hellooo\"))  # Output: helo
```

**Run**: `python Python/two`  
**Expected Output**: `helo`

## SQL Analytics (SQLite)

### `SQL/clinic.sql` - Clinic Sales Analysis
**Schema**: Clinics, customers, sales, expenses. Data for 2021 (MH, India).

**Key Queries**:
1. Revenue by sales channel (Direct/Online).
2. Top 10 customer spend.
3. Monthly revenue/expense/profit status (Sep 2021).
4. Top profitable clinic per city (Sep).
5. 2nd least profitable clinic per state (Sep).

**Setup & Run**:
```
sqlite3 clinic.db
.read SQL/clinic.sql
```
Execute queries 1-5 sequentially.

### `SQL/hotel.sql` - Hotel Bookings Analysis
**Schema**: Users, items, bookings, commercials. Data 2021.

**Key Queries**:
1. Latest room per user.
2. Total billing amount per booking (Nov 2021).
3. Bills > ₹1000 (Oct 2021).
4. Most/least ordered items per month.
5. 2nd highest spender per month.

**Setup & Run**:
```
sqlite3 hotel.db
.read SQL/hotel.sql
```

## Spreadsheet Analysis
- **File**: `Spreadsheets/Ticket Management System.xlsx`
- Open in Excel/Google Sheets/LibreOffice for ticket data tracking, summaries, charts.

## Quick Start
1. **Python**: `cd Python && python one` or `python two`.
2. **SQL**: Install sqlite3, run setup above, query!
3. **Excel**: Double-click to open.

No additional dependencies required. All code is self-contained and runnable.

## Sample Outputs
- Python: As shown above.
- SQL: Run queries to see results (e.g., Clinic Q1: Direct/Online totals).


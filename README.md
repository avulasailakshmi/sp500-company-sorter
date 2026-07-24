# S&P 500 Company Sorter

A Bash script that downloads the S&P 500 constituents CSV and outputs:

- Company name
- Headquarters location
- Founding year

The results are sorted by founding year in ascending order.

## Dataset

The script uses this CSV by default:

```text
https://raw.githubusercontent.com/datasets/s-and-p-500-companies/refs/heads/main/data/constituents.csv
```

## Requirements

- Bash 4+
- `curl`
- POSIX-compatible `awk`
- `sort`

No third-party package installation is required.

## Run

```bash
chmod +x sp500_companies.sh
./sp500_companies.sh
```

The output is tab-separated:

```text
Company Name    Location                     Founding Year
BNY Mellon      New York City, New York      1784
...
```

Save the output to a file:

```bash
./sp500_companies.sh > companies.tsv
```

You can also provide another URL or a local CSV file for testing:

```bash
./sp500_companies.sh "https://example.com/companies.csv"
./sp500_companies.sh ./tests/fixtures/constituents_sample.csv
```

## Why the script uses a CSV-aware parser

Several fields contain commas inside quoted values, such as `"Block, Inc."` and `"New York City, New York"`. Splitting each line with `cut -d,` would corrupt those fields. The included `awk` parser handles quoted commas and escaped double quotes.

The `Founded` column can contain notes such as `2013 (1888)`. The script uses the first four-digit value as the founding year, matching the dataset's primary year.

## Test

```bash
./tests/test.sh
```

Expected result:

```text
All tests passed.
```

# CoreLogic Data Guide

## Where the files are saved

The download dated 2026-12-09 is organized as:

```text
data/corelogic/2026-12-09/
├── MARKETTRENDS_*.zip
├── RT_*.zip
└── extracted/
    ├── MARKETTRENDS_*.csv
    └── RT_*.csv
```

The ZIP archives are the original vendor deliveries. The CSVs in `extracted/`
are copies of their contents, kept separately so the original downloads remain
available for verification. The whole `data/corelogic/` tree is excluded from
Git by `.gitignore`; these files remain local to the working copy.

## Downloading and extracting

In `pull_corelogic.R`, set `mode` to `"download"`, set `local_directory` to a
new or existing date folder, and list the requested server filenames in
`remote_files`. The script uses explicit FTPS (AuthTLS) on port 21 and obtains
the password from the `corelogic_ftp` keyring entry for user `gtotten`.

After the download, run this from the repository root to extract all ZIPs for
that date into one folder:

```r
# Set the folder that contains the downloaded ZIP archives.
archive_directory <- file.path("data", "corelogic", "2026-12-09")

# Create a separate destination for the extracted CSVs.
csv_directory <- file.path(archive_directory, "extracted")
dir.create(csv_directory, recursive = TRUE, showWarnings = FALSE)

# Find each ZIP in the date folder and extract its contents.
zip_files <- list.files(
  archive_directory,
  pattern = "[.]zip$",
  full.names = TRUE
)
purrr::walk(zip_files, \(zip_file) {
  utils::unzip(zip_file, exdir = csv_directory)
})

# List the resulting CSV files for a quick check.
list.files(csv_directory, pattern = "[.]csv$", full.names = TRUE)
```

The current extraction contains eight CSVs, one from each ZIP. The destination
folder is date-specific; use the corresponding date folder when extracting a
later delivery.

## Dataset inventory

All eight files cover Colorado geographies. `YYYYMM` is a numeric year-month
field in `YYYYMM` form, not a daily date. In the 2026-12-09 delivery, all files
end at 2026-09. The `MARKETTRENDS` series begin in 2000-01; the `RT` series
begin in 2012-01.

| Archive | Rows | Geography units | Periods |
|---|---:|---:|---|
| `MARKETTRENDS_BY_CBSA_202609.zip` | 5,457 | 17 CBSAs | 2000-01 to 2026-09 |
| `MARKETTRENDS_BY_COUNTY_202609.zip` | 20,544 | 64 counties | 2000-01 to 2026-09 |
| `MARKETTRENDS_BY_STATE_202609.zip` | 321 | 1 state | 2000-01 to 2026-09 |
| `MARKETTRENDS_BY_ZIP_202609.zip` | 191,792 | 636 ZIP codes | 2000-01 to 2026-09 |
| `RT_CBSA.zip` | 37,170 | 17 CBSAs | 2012-01 to 2026-09 |
| `RT_COUNTY.zip` | 119,750 | 60 counties | 2012-01 to 2026-09 |
| `RT_STATE.zip` | 2,478 | 1 state | 2012-01 to 2026-09 |
| `RT_ZIP.zip` | 774,005 | 432 ZIP codes | 2012-01 to 2026-09 |

The county and ZIP coverage counts differ between the two product groups. Do
not assume the `MARKETTRENDS` and `RT` files contain identical sets of areas.
The observed candidate keys are unique in these delivered files:

- `MARKETTRENDS`: geography code + `YYYYMM`.
- `RT`: geography code + `YYYYMM` + `PROPERTY_TYPE` + `COUNT_BEDROOMS`.

The duplicate-key check found no repeated keys in any of the eight CSVs.

## Schemas

Each product group shares its measure columns across geographic levels. The
geographic columns vary by file:

| Level | Geographic columns |
|---|---|
| CBSA | `CBSA_CODE`, `CBSA_NAME` |
| County | `STATE_CODE`, `STATE_NAME`, `FIPS_CODE`, `COUNTY_NAME` |
| State | `STATE_CODE`, `STATE_NAME` |
| ZIP | `STATE_CODE`, `STATE_NAME`, `FIPS_CODE`, `COUNTY_NAME`, `ZIP_CODE` |

Each file also includes the time columns `YYYYMM` and `DATA_PERIOD`.

### MARKETTRENDS

The four `MARKETTRENDS` files have 36 columns at CBSA and state level, 38 at
county level, and 39 at ZIP level. Add the geographic columns above and these
measure columns to obtain each file's complete schema:

```text
DELINQ_90PL_DAYS, FORECLOSURES, REO, LOAN_COUNT, PRE_FC_FILINGS,
COMPL_FCLS,
NEW_CONSTR_COUNT, NEW_CONSTR_MEAN, NEW_CONSTR_MED,
RESALE_COUNT, RESALE_SALE_MEAN, RESALE_SALE_MED,
REO_SALE_COUNT, REO_SALE_MEAN, REO_SALE_MED,
SHORT_SALE_COUNT, SHORT_SALE_MEAN, SHORT_SALE_MED,
OTHER_SALE_COUNT, OTHER_SALE_MEAN, OTHER_SALE_MED,
TOTAL_SALE_COUNT, TOTAL_SALE_MEAN, TOTAL_SALE_MED,
TOTAL_MED_LTV, NE_LOANS, EQUITY_PCT, NE_SHARE, RES_HOUSE_STK,
PCT_NONOWN_PURC, PCT_NONOWN_REFI, PCT_NONOWN_TOT
```

The names indicate measures for 90-plus-day delinquencies, foreclosure and
REO activity, loan counts, pre-foreclosure filings, and sale counts and prices
by sale type. The remaining fields appear to describe loan-to-value, equity,
housing stock, and non-owner purchase/refinance shares. These descriptions are
interpretations of the column names, not a substitute for CoreLogic's field
definitions. Confirm terms such as `NE_LOANS` and `NE_SHARE` against the
vendor's data dictionary before using them in published analysis.

### RT

The four `RT` files have 15 columns at CBSA and state level, 17 at county
level, and 18 at ZIP level. Add the geographic columns above, these two
classification columns, and the measure columns:

```text
PROPERTY_TYPE, COUNT_BEDROOMS,
RENT_MEAN, RENT_MED, RENT_MIN, RENT_MAX,
RENT_SQFT_MEAN, RENT_SQFT_MED,
CAP_RATE_MEAN, CAP_RATE_MED, VACANCY_RATE
```

Observed `PROPERTY_TYPE` values are `Single Family Attached`, `Single Family
Combined`, and `Single Family Detached`. `COUNT_BEDROOMS` includes 1 through 4;
some rows have no bedroom count. The other fields are labeled as rent level,
rent per square foot, capitalization rate, and vacancy measures. The vendor's
data dictionary should be used to confirm units and calculation definitions.

## Types, missing values, and joins

The CSV importer inferred metric columns as numeric and names/categories as
character. Geographic codes are not typed consistently: `ZIP_CODE` and
`CBSA_CODE` were inferred as numeric in these files, while `FIPS_CODE` and
`STATE_CODE` were inferred as character. Read geographic codes as character
when they will be used as identifiers or join keys. This avoids loss of
leading zeros in other deliveries and prevents accidental numeric joins.

Missing values are not all equivalent to zero. Some sale measures are sparse,
and `EQUITY_PCT` is not observed before 2009-09 in this delivery. Check missing
rates by field, geography, and period before calculating totals or trends.
For `RT`, retain the property type and bedroom count as part of the observation
key when comparing or joining rows.

## Loading the extracted files

This example reads every CSV and explicitly imports geographic codes as text.
The parser ignores identifier specifications that do not occur in a given
geographic-level file.

```r
# Locate the CSVs extracted for this download date.
csv_files <- list.files(
  file.path("data", "corelogic", "2026-12-09", "extracted"),
  pattern = "[.]csv$",
  full.names = TRUE
)

# Read each file header so parser overrides match that file's schema.
read_corelogic_csv <- function(csv_file) {
  field_names <- names(readr::read_csv(
    csv_file,
    n_max = 0,
    show_col_types = FALSE
  ))

  # Keep geographic identifiers as text and infer the remaining columns.
  identifier_columns <- intersect(
    c("STATE_CODE", "FIPS_CODE", "ZIP_CODE", "CBSA_CODE"),
    field_names
  )
  column_specs <- c(
    list(.default = readr::col_guess()),
    stats::setNames(
      rep(list(readr::col_character()), length(identifier_columns)),
      identifier_columns
    )
  )
  column_types <- do.call(readr::cols, column_specs)

  # Read the complete table using the file-specific column types.
  readr::read_csv(
    csv_file,
    col_types = column_types,
    show_col_types = FALSE
  )
}

# Load the CSVs into a named list keyed by filename.
corelogic_data <- purrr::map(
  stats::setNames(csv_files, tools::file_path_sans_ext(basename(csv_files))),
  read_corelogic_csv
)

# Return row and column counts for a quick import check.
purrr::map_dfr(corelogic_data, \(data) {
  tibble::tibble(rows = nrow(data), columns = ncol(data))
}, .id = "dataset")
```
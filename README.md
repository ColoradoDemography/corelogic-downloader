# corelogic-downloader

## Project layout

```text
corelogic-downloader/
├── data/
│   └── corelogic/
│       └── YYYY-MM-DD/        Downloaded ZIP files for that download date
│           └── extracted/     CSV files unpacked from those ZIP files
├── dashboard.qmd            Static Quarto dashboard using DuckDB-WASM
├── pull_corelogic.R        Lists or downloads files from the CoreLogic server
├── .gitignore              Keeps downloaded CoreLogic data out of Git
├── DATA_GUIDE.md           Dataset structure, coverage, and loading notes
└── README.md               Project and folder guide
```

The downloader saves ZIP files under `data/corelogic/YYYY-MM-DD/`, using the
date the files are downloaded. Extracted CSV files belong in that date's
`extracted/` subfolder. The `data/corelogic/` directory is ignored by Git so
vendor data stay local and are not committed to the repository. The R script
contains the server, remote directory, mode, and filenames to retrieve; the
password is read from the local keyring.

See [DATA_GUIDE.md](DATA_GUIDE.md) for the eight datasets' schemas, periods,
geographic coverage, and instructions for downloading, extracting, and
loading the files.

## Dashboard and deployment

`dashboard.qmd` renders to a static HTML page and uses DuckDB-WASM in the
visitor's browser. Visitors select the extracted CSV files from their own
computer; the files are queried locally and are not uploaded to the site. This
keeps the CoreLogic source data out of GitHub and makes the dashboard suitable
for GitHub Pages without a Shiny server. The first load requires a network
connection to download the DuckDB-WASM and charting modules from their CDNs.

The CSVs are large, especially `RT_ZIP.csv`; loading and querying them requires
browser memory and time. For full coverage, select all eight CSVs from the
`extracted/` folder. If visitors should not need local copies, a separate
authorized data-hosting and server-side query design will be needed.

The GitHub Actions workflow in `.github/workflows/pages.yml` renders the
dashboard and deploys it to GitHub Pages when changes are pushed to `main`.
To enable deployment, set the repository's Pages source to **GitHub Actions**
under **Settings > Pages**. The workflow publishes the generated `index.html`
and `dashboard_files/` directory; neither needs to be committed. To render
locally, run `quarto render dashboard.qmd`.
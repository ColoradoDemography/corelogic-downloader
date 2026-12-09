# Set the remote folder and filenames to retrieve from CoreLogic.
host <- "ftp.truestandings.com"
protocol <- "ftps"
mode <- "download"
remote_directory <- "state_colorado_mt_rt"
remote_files <- c(
  "MARKETTRENDS_BY_CBSA_202609.zip",
  "MARKETTRENDS_BY_COUNTY_202609.zip",
  "MARKETTRENDS_BY_STATE_202609.zip",
  "MARKETTRENDS_BY_ZIP_202609.zip",
  "RT_CBSA.zip",
  "RT_COUNTY.zip",
  "RT_STATE.zip",
  "RT_ZIP.zip"
)
local_directory <- file.path("data", "corelogic", "2026-12-09")

# Keep the keyring identity and FTP login aligned with the saved credential.
ftp_username <- "gtotten"
keyring_service <- "corelogic_ftp"

# Validate the connection settings before requesting the password.
if (!protocol %in% c("sftp", "ftps")) {
  stop("`protocol` must be either 'sftp' or 'ftps'.", call. = FALSE)
}

if (!mode %in% c("list", "download")) {
  stop("`mode` must be either 'list' or 'download'.", call. = FALSE)
}

if (mode == "download" && !length(remote_files)) {
  stop(
    "Set `remote_files` to one or more filenames before running this script.",
    call. = FALSE
  )
}

if (
  mode == "download" &&
    (any(grepl("[/\\\\]", remote_files)) || any(remote_files %in% c(".", "..")))
) {
  stop("`remote_files` must contain filenames, not paths.", call. = FALSE)
}

# Retrieve the password from Windows Credential Manager through keyring.
ftp_password <- keyring::key_get(
  service = keyring_service,
  username = ftp_username
)

# Build a curl handle for SFTP or explicit FTPS (AuthTLS).
port <- if (protocol == "sftp") 22L else 21L
handle_options <- list(
  username = ftp_username,
  password = ftp_password
)

if (protocol == "ftps") {
  handle_options$use_ssl <- 3L
}

handle <- do.call(curl::new_handle, handle_options)
scheme <- if (protocol == "sftp") "sftp" else "ftp"
remote_directory <- gsub("^/+|/+$", "", remote_directory)
remote_base <- paste0(
  scheme,
  "://",
  host,
  ":",
  port,
  if (nzchar(remote_directory)) paste0("/", remote_directory) else ""
)

# List the remote directory without downloading any files.
if (mode == "list") {
  listing <- curl::curl_fetch_memory(
    url = paste0(remote_base, "/"),
    handle = handle
  )
  writeLines(rawToChar(listing$content))
} else {
  # Create the destination directory and download each requested file.
  dir.create(local_directory, recursive = TRUE, showWarnings = FALSE)

  for (remote_file in remote_files) {
    remote_url <- paste0(
      remote_base,
      "/",
      curl::curl_escape(remote_file)
    )
    local_file <- file.path(local_directory, remote_file)

    curl::curl_download(
      url = remote_url,
      destfile = local_file,
      quiet = FALSE,
      mode = "wb",
      handle = handle
    )
  }

  # Return the downloaded file paths for inspection when run interactively.
  file.path(local_directory, remote_files)
}

#' Command for `py_require` for `harnet`
#'
#' Declares the Python packages `harnet` needs: `actipy` (reading device
#' files and processing), `torch`, `numpy`, `pandas` and `scipy`.  The
#' models themselves are downloaded by `torch.hub` when first loaded.
#'
#' @param ... arguments to pass to [reticulate::py_require()]
#'
#' @returns The result of [reticulate::py_require()], invisibly.
#' @export
py_require_harnet = function(...) {
  reticulate::py_require(
    harnet_python_packages(),
    python_version = harnet_python_version(),
    ...)
}

harnet_python_version = function() {
  ">=3.10"
}

harnet_python_packages = function(os_type = .Platform$OS.type,
                                  sysname = Sys.info()[["sysname"]],
                                  machine = Sys.info()[["machine"]]) {
  packages = c(
    "actipy==3.8.3",
    "torch",
    "numpy",
    "pandas",
    "scipy"
  )

  # Pin torch only on Windows, where the latest release can fail to load
  # c10.dll in the GitHub Actions runner (as in actinet).
  if (identical(os_type, "windows")) {
    packages[packages == "torch"] = "torch==2.8.0"
  }
  # The last torch for Intel macOS is 2.2.2, which is built against NumPy 1.x
  if (identical(sysname, "Darwin") && identical(machine, "x86_64")) {
    packages[packages == "numpy"] = "numpy<2"
  }
  packages
}

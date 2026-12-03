#' Check the Python Modules for `harnet`
#'
#' @return `have_harnet` and `harnet_check` return a logical value: whether
#' `torch`, `actipy`, `pandas`, `numpy` and `scipy` are available (and, for
#' `harnet_check`, the `harnet` pipeline can be imported).  `harnet_versions`
#' returns the versions of these modules.
#' @export
#' @rdname harnet_setup
#' @examples
#' \donttest{
#'   if (harnet_check()) {
#'      harnet_versions()
#'   }
#' }
have_harnet = function() {
  all(vapply(harnet_modules(), reticulate::py_module_available,
             logical(1)))
}

harnet_modules = function() {
  c("torch", "actipy", "pandas", "numpy", "scipy")
}

#' @export
#' @rdname harnet_setup
harnet_check = function() {
  ok = tryCatch(have_harnet(), error = function(e) FALSE)
  if (!isTRUE(ok)) {
    return(FALSE)
  }
  res = try({
    hn_pipeline(convert = FALSE)
  }, silent = TRUE)
  !inherits(res, "try-error")
}

module_version = function(module = "numpy") {
  assertthat::assert_that(assertthat::is.string(module))
  if (!reticulate::py_module_available(module)) {
    stop(paste0(module, " is not installed!"))
  }
  df = reticulate::py_list_packages()
  df$version[df$package == module]
}

#' @export
#' @rdname harnet_setup
harnet_versions = function() {
  vapply(harnet_modules(), function(m) {
    v = module_version(m)
    if (length(v) == 0) NA_character_ else v[1]
  }, character(1))
}

#' Run `harnet` in a Separate R Process
#'
#' Runs [harnet()] in a new R session with [callr::r()], so the Python
#' environment (and the memory used by `torch`) does not stay in the
#' current session.
#'
#' @param ... arguments to pass to [harnet::harnet]
#' @param pyenv_function function that sets up Python in the new session.
#' By default, it calls [harnet::py_require_harnet()].  If this function
#' has an `args` argument, it is given the list of arguments for
#' [harnet()] and its output is used as those arguments.
#' @param show Logical, whether to show the standard output on the
#' screen while the child process is running, passed to [callr::r()]
#'
#' @return The output of [harnet()]
#' @export
py_harnet = function(
    ...,
    pyenv_function = function() {
      harnet::py_require_harnet()
    },
    show = TRUE
) {
  rlang::check_installed("callr")
  callr::r(
    show = show,
    func = function(..., pyenv_function) {
      args = list(...)
      if ("args" %in% methods::formalArgs(pyenv_function)) {
        args = pyenv_function(args)
      } else {
        pyenv_function()
      }
      do.call(harnet::harnet, args = args)
    },
    args = list(..., pyenv_function = pyenv_function)
  )
}

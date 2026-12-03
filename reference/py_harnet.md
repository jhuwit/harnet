# Run `harnet` in a Separate R Process

Runs [`harnet()`](https://jhuwit.github.io/harnet/reference/harnet.md)
in a new R session with
[`callr::r()`](https://callr.r-lib.org/reference/r.html), so the Python
environment (and the memory used by `torch`) does not stay in the
current session.

## Usage

``` r
py_harnet(
  ...,
  pyenv_function = function() {
     harnet::py_require_harnet()
 },
  show = TRUE
)
```

## Arguments

- ...:

  arguments to pass to
  [harnet](https://jhuwit.github.io/harnet/reference/harnet.md)

- pyenv_function:

  function that sets up Python in the new session. By default, it calls
  [`py_require_harnet()`](https://jhuwit.github.io/harnet/reference/py_require_harnet.md).
  If this function has an `args` argument, it is given the list of
  arguments for
  [`harnet()`](https://jhuwit.github.io/harnet/reference/harnet.md) and
  its output is used as those arguments.

- show:

  Logical, whether to show the standard output on the screen while the
  child process is running, passed to
  [`callr::r()`](https://callr.r-lib.org/reference/r.html)

## Value

The output of
[`harnet()`](https://jhuwit.github.io/harnet/reference/harnet.md)

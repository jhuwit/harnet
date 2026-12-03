harnet_check_result = function() {
  tryCatch(
    suppressMessages(suppressWarnings(harnet_check())),
    error = function(e) FALSE
  )
}

skip_if_harnet_unavailable = function() {
  skip_on_cran()
  skip_if_not(harnet_check_result(),
              "The required Python modules are unavailable")
  skip_if_not(curl::has_internet(), "Internet access is unavailable")
}

skip_on_model_download_error = function(code) {
  tryCatch(
    code(),
    error = function(e) {
      message = conditionMessage(e)
      if (grepl(paste0("download|network|internet|connection|resolve|",
                       "timeout|timed out|ssl|certificate|http|url|fetch"),
                message, ignore.case = TRUE)) {
        skip(paste("The harnet model could not be downloaded:", message))
      }
      stop(e)
    }
  )
}

expect_same_result = function(a, b) {
  expect_identical(a$epochs$clock_time, b$epochs$clock_time)
  expect_identical(a$epochs$valid, b$epochs$valid)
  expect_identical(a$features, b$features)
  expect_identical(a$logits, b$logits)
}

test_that("file, CSV, pickle and data.frame inputs give identical results", {
  skip_if_harnet_unavailable()
  file = system.file("extdata/P30_wrist100.csv.gz", package = "harnet")
  model = skip_on_model_download_error(function() {
    hn_load_model(epoch_len = 10, device = "cpu", verbose = FALSE)
  })
  info = hn_model_info(model)
  expect_equal(info$n_features, 1024L)

  from_file = suppressWarnings(
    harnet(file, epoch_len = 10, model = model, device = "cpu",
           verbose = FALSE))
  expect_s3_class(from_file, "harnet_result")
  expect_equal(nrow(from_file$features), nrow(from_file$epochs))
  expect_equal(ncol(from_file$features), 1024L)
  expect_gt(sum(from_file$epochs$valid), 150)
  expect_equal(from_file$info$SampleRate, 100)
  expect_equal(from_file$info$ResampleRate, 30)

  df = readr::read_csv(file, show_col_types = FALSE, progress = FALSE)
  expect_equal(attr(df$time, "tzone"), "UTC")
  direct = suppressWarnings(
    harnet(df, epoch_len = 10, model = model, device = "cpu",
           verbose = FALSE))
  via_csv = suppressWarnings(
    harnet(df, epoch_len = 10, model = model, device = "cpu",
           pass_method = "csv", verbose = FALSE))
  expect_same_result(from_file, direct)
  expect_same_result(from_file, via_csv)
  expect_equal(direct$epochs$time, from_file$epochs$time)

  # the same clock times in another time zone give the same results
  df_ny = df
  df_ny$time = as.POSIXct(format(df$time, "%Y-%m-%d %H:%M:%OS6"),
                          tz = "America/New_York")
  ny = suppressWarnings(
    harnet(df_ny, epoch_len = 10, model = model, device = "cpu",
           verbose = FALSE))
  expect_same_result(from_file, ny)
  expect_equal(attr(ny$epochs$time, "tzone"), "America/New_York")
  expect_equal(format(ny$epochs$time[1], "%Y-%m-%d %H:%M:%S"),
               substr(from_file$epochs$clock_time[1], 1, 19))

  pd = reticulate::import("pandas", convert = FALSE)
  pkl = tempfile(fileext = ".pkl")
  pdf = pd$read_csv(file, parse_dates = list("time"), index_col = "time")
  pdf$to_pickle(pkl)
  from_pkl = suppressWarnings(
    harnet(pkl, epoch_len = 10, model = model, device = "cpu",
           verbose = FALSE))
  expect_same_result(from_file, from_pkl)
})

test_that("harnet5 and harnet30 return the expected dimensions", {
  skip_if_harnet_unavailable()
  file = system.file("extdata/P30_wrist100.csv.gz", package = "harnet")
  for (epoch_len in c(5, 30)) {
    out = skip_on_model_download_error(function() {
      suppressWarnings(
        harnet(file, epoch_len = epoch_len, device = "cpu", verbose = FALSE,
               model_args = list(class_num = 4)))
    })
    expect_equal(ncol(out$features), if (epoch_len == 5) 512L else 1024L)
    expect_equal(ncol(out$logits), 4L)
    expect_equal(unname(rowSums(out$probabilities[out$epochs$valid, ])),
                 rep(1, sum(out$epochs$valid)), tolerance = 1e-6)
    expect_equal(nrow(out$epochs), ceiling(1800 / epoch_len) + 1)
  }
})

test_that("py_harnet runs in a child process", {
  skip_if_harnet_unavailable()
  file = system.file("extdata/P30_wrist100.csv.gz", package = "harnet")
  out = skip_on_model_download_error(function() {
    py_harnet(file = file, epoch_len = 30, device = "cpu", verbose = FALSE,
              show = FALSE)
  })
  expect_s3_class(out, "harnet_result")
  expect_equal(ncol(out$features), 1024L)
})

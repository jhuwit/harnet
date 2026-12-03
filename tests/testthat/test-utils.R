test_that("renamer replaces selected column names", {
  data = data.frame(a = 1, b = 2, c = 3)
  expect_named(
    harnet:::renamer(data, old = c("a", "c"), new = c("x", "z")),
    c("x", "b", "z")
  )
  expect_error(harnet:::renamer(data, old = c("a", "b"), new = "x"))
})

test_that("hn_rename_data normalizes accelerometer columns", {
  time = as.POSIXct("2024-01-01 00:00:00", tz = "UTC")
  data = data.frame(time = time, x = 1, y = 2, z = 3, extra = 4)
  expect_named(hn_rename_data(data), c("time", "x", "y", "z"))
  data$Temperature = 20
  expect_named(hn_rename_data(data), c("time", "x", "y", "z", "temperature"))
  expect_named(
    hn_rename_data(data.frame(HEADER_TIME_STAMP = time, X = 1, Y = 2, Z = 3)),
    c("time", "x", "y", "z")
  )
  expect_named(
    hn_rename_data(data.frame(HEADER_TIMESTAMP = time, X = 1, Y = 2, Z = 3)),
    c("time", "x", "y", "z")
  )
  expect_error(hn_rename_data(list(x = 1)))
  expect_error(hn_rename_data(data.frame(x = 1, y = 2, z = 3)))
})

test_that("hn_clock_us keeps clock time in the data's time zone", {
  utc = as.POSIXct("2024-01-01 12:00:00.123456", tz = "UTC")
  ny = as.POSIXct("2024-01-01 12:00:00.123456", tz = "America/New_York")
  expect_equal(harnet:::hn_clock_us(utc), harnet:::hn_clock_us(ny))
  expect_equal(
    harnet:::hn_format_clock_us(harnet:::hn_clock_us(ny)),
    "2024-01-01 12:00:00.123456"
  )
  # across a daylight saving change, each time keeps its own clock time
  x = as.POSIXct(c("2024-03-10 01:59:59", "2024-03-10 03:00:00"),
                 tz = "America/New_York")
  expect_equal(diff(harnet:::hn_clock_us(x)), 3601 * 1e6)
  expect_equal(
    harnet:::hn_format_clock_us(harnet:::hn_clock_us(x)),
    c("2024-03-10 01:59:59.000000", "2024-03-10 03:00:00.000000")
  )
  expect_equal(
    harnet:::hn_clock_us("2024-01-01 12:00:00.5"),
    harnet:::hn_clock_us(as.POSIXct("2024-01-01 12:00:00.5", tz = "UTC"))
  )
  expect_error(harnet:::hn_clock_us(1:3))
  expect_error(harnet:::hn_clock_us(as.POSIXct(NA)))
})

test_that("hn_write_csv writes microsecond clock times, chunk independent", {
  data = data.frame(
    TIME = as.POSIXct("2024-01-01 00:00:00", tz = "Europe/London") +
      (0:9) / 85.7,
    X = seq(0, 1, length.out = 10), Y = 2, Z = 3
  )
  p1 = hn_write_csv(data, chunk_size = 3)
  p2 = hn_write_csv(data)
  expect_identical(readLines(p1), readLines(p2))
  lines = readLines(p1)
  expect_equal(lines[1], "time,x,y,z")
  expect_match(lines[2], "^2024-01-01 00:00:00\\.000000,0,2,3$")
  expect_match(lines[3], "^2024-01-01 00:00:00\\.011669,")
  expect_true(file.exists(hn_write_csv(data[0, ])))
})

test_that("null-or validators accept NULL and validate values", {
  expect_true(harnet:::null_or_scalar(NULL))
  expect_false(harnet:::null_or_scalar(1:2))
  expect_true(harnet:::null_or_string("x"))
  expect_false(harnet:::null_or_string(c("x", "y")))
  expect_true(harnet:::null_or_count(1))
  expect_false(harnet:::null_or_count(1.5))
  expect_true(harnet:::null_or_logical(TRUE))
  expect_false(harnet:::null_or_logical(c(TRUE, FALSE)))
  expect_true(harnet:::null_or_number(85.7))
  expect_false(harnet:::null_or_number(-1))
  expect_false(harnet:::null_or_number(c(1, 2)))
})

test_that("softmax rows sum to one", {
  x = matrix(c(1, 2, 3, 1000, 1000, 1000), nrow = 2, byrow = TRUE)
  p = harnet:::softmax_rows(x)
  expect_equal(rowSums(p), c(1, 1))
  expect_equal(p[2, ], rep(1 / 3, 3))
})

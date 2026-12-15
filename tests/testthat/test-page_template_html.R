context("Page Template HTML Tests")



test_that("get_titles_html function works as expected.", {
  
  
  rpt <- create_report("", output_type = "HTML", font = "Arial", 
                       font_size = 12) %>%
    titles("Hello", "here is \n something", blank_row = "below") %>%
    footnotes("Goodbye", blank_row = "below")
  
  rpt <- page_setup_html(rpt)
  
  t <- get_titles_html(rpt$titles, 6, rpt)
  t
  expect_equal(length(t$html), 1)
  expect_equal(t$lines, 4)

})

test_that("get_titles_html function works as expected with font_size.", {
  
  #Different title font size will change title lines
  rpt <- create_report("", output_type = "HTML", font = "Arial", 
                       font_size = 9) %>%
    titles("a a a a a a a a a",
           width = 1)
  
  rpt <- page_setup_html(rpt)
  t9 <- get_titles_html(rpt$titles, 1, rpt)
  expect_equal(length(t9$html), 1)
  expect_equal(t9$lines, 2)
  
  rpt <- create_report("", output_type = "HTML", font = "Arial", 
                       font_size = 9) %>%
    titles("a a a a a a a a a",
           font_size = 14,
           width = 1)
  
  rpt <- page_setup_html(rpt)
  t14 <- get_titles_html(rpt$titles, 1, rpt)
  expect_equal(length(t14$html), 1)
  # Two title lines at 14pt (estimated from 12pt row height) plus one blank
  # row at content row height (0.148 in), converted to lines of content size
  expect_equal(t14$lines, (2 * 0.1911765 * 14 / 12 + 0.148) / 0.148)
})



test_that("get_footnotes_html function works as expected.", {
  
  
  rpt <- create_report("", output_type = "HTML", font = "Arial", 
                       font_size = 12) %>%
    titles("Hello", blank_row = "below") %>%
    footnotes("Goodbye", blank_row = "below")
  
  rpt <- page_setup_html(rpt)
  
  t <- get_footnotes_html(rpt$footnotes, 6, rpt)
  t
  expect_equal(t$html,
               paste0("<table ",
                      "style=\"width:9in;text-align: left;\">", 
                      "\n<tr><td style=\"width:9in;text-align: left;", 
                      "vertical-align:text-top;\">Goodbye</td>\n",
                      "</tr>\n<tr><td colspan=\"1\">&nbsp;</td></tr>\n</table>"))
  expect_equal(t$lines, 2)
  
})

test_that("get_footnotes_html function works as expected with font_size.", {
  
  rpt <- create_report("", output_type = "HTML", font = "Arial", 
                       font_size = 12) %>%
    footnotes("a a a a a a a a a",
              width = 1)
  
  rpt <- page_setup_html(rpt)
  f12 <- rpt$page_template$footnotes
  
  expect_equal(f12$lines, 3)
  expect_equal(f12$html,
               paste0("<table style=\"width:1in;text-align: left;",
                      "\">\n<tr><td colspan=\"1\">&nbsp;",
                      "</td></tr>\n<tr><td style=\"width:1in;",
                      "text-align: left;vertical-align:text-top;",
                      "\">a&nbsp;a&nbsp;a&nbsp;a&nbsp;a&nbsp;a&nbsp;",
                      "a<br>a&nbsp;a</td>\n</tr>\n</table>")
               )
  
  rpt <- create_report("", output_type = "HTML", font = "Arial", 
                       font_size = 12) %>%
    footnotes("a a a a a a a a a",
              width = 1, font_size = 8)
  
  rpt <- page_setup_html(rpt)
  f8 <- rpt$page_template$footnotes

  # One blank row at content row height (0.1911765 in) plus one footnote
  # line at 8pt (0.127451 in), converted to lines of content size
  expect_equal(f8$lines, (0.1911765 + 0.127451) / 0.1911765)
  expect_equal(f8$html,
               paste0("<table style=\"width:1in;text-align: left;",
                      "\">\n<tr><td colspan=\"1\">&nbsp;",
                      "</td></tr>\n<tr><td style=\"width:1in;",
                      "font-size:8pt;text-align: left;vertical-align:text-top;",
                      "\">a&nbsp;a&nbsp;a&nbsp;a&nbsp;a&nbsp;a&nbsp;a&nbsp;",
                      "a&nbsp;a</td>\n</tr>\n</table>")
               )

})

test_that("get_rh_html function works as expected.", {

  expect_equal(get_rh_html("Arial", 10), 0.1585366)
  expect_equal(get_rh_html("Times", 10), 0.17)
  expect_equal(get_rh_html("Arial", 12), 0.1911765)

  # Font sizes without measured values are estimated from 12pt
  expect_equal(get_rh_html("Arial", 14), 0.1911765 * 14 / 12)

  # Units in cm
  expect_equal(get_rh_html("Arial", 12, "cm"), ccm(0.1911765))

})

test_that("get_titles_html converts mixed title blocks to content size.", {

  rpt <- create_report("", output_type = "HTML", font = "Arial",
                       font_size = 10) %>%
    titles("Big", font_size = 14, blank_row = "none") %>%
    titles("Normal", blank_row = "below")

  rpt <- page_setup_html(rpt)
  t <- get_titles_html(rpt$titles, 6, rpt)

  # Only the block with a different font size is scaled.
  # Second block: one title line and one blank row at content row height.
  expect_equal(t$lines, (0.1911765 * 14 / 12 + 2 * 0.1585366) / 0.1585366)

})

test_that("get_footnotes_html converts mixed footnote blocks to content size.", {

  rpt <- create_report("", output_type = "HTML", font = "Arial",
                       font_size = 10) %>%
    footnotes("Big", font_size = 12, blank_row = "none") %>%
    footnotes("Normal", blank_row = "above")

  rpt <- page_setup_html(rpt)
  f <- get_footnotes_html(rpt$footnotes, 6, rpt)

  # Only the block with a different font size is scaled.
  # Second block: one blank row and one footnote line at content row height.
  expect_equal(f$lines, (0.1911765 + 2 * 0.1585366) / 0.1585366)

})

test_that("get_titles_html and get_footnotes_html work with cm units.", {

  rpt <- create_report("", output_type = "HTML", font = "Arial",
                       font_size = 10, units = "cm") %>%
    titles("Big", font_size = 14, blank_row = "none") %>%
    footnotes("Small", font_size = 8, blank_row = "none")

  rpt <- page_setup_html(rpt)
  t <- get_titles_html(rpt$titles, 15, rpt)
  f <- get_footnotes_html(rpt$footnotes, 15, rpt)

  # Ratios to the content row height are the same as in inches
  expect_equal(t$lines, (0.1911765 * 14 / 12) / 0.1585366)
  expect_equal(f$lines, 0.127451 / 0.1585366)

})


test_that("get_title_header_html function works as expected.", {

  rpt2 <- create_report("", font = "Arial", font_size = 12) %>%
    title_header("Hello", right = paste("Right here is something",
    "really long that will wrap and wrap and wrap and wrap keep wrapping"))

  rpt2 <- page_setup_html(rpt2)

  th <- get_title_header_html(rpt2$title_hdr, 6, rpt2)
  th
  expect_equal(nchar(th$html) > 1, TRUE)
  expect_equal(th$lines, 4) 

})


test_that("get_page_header_html works as expected.", {

  rpt3 <- create_report("", font = "Arial", font_size = 12) %>%
    page_header(left= c("Hello"),
                right = paste("Right here is something that might wrap.",
                              "If it is long enough so let's make it longer",
                              "If it is long enough so let's make it longer",
                              "If it is long enough so let's make it longer")) %>%
    page_footer("Left", "Center", "Right here is something")

  rpt3 <- page_setup_html(rpt3)

  ph <- get_page_header_html(rpt3)
  ph

  expect_equal(ph$lines, 3) 
  
  # Output error as expected
  image_path <- "data/logo.jpg"
  
  rpt4 <- create_report("", font = "Arial", font_size = 12) %>%
    header_image(image_path, height = 0.5, width = 0.8, align = "left")
  
  expect_error(
    ret <- get_page_header_html(rpt4),
    "`page_header` must be used when using `header_image`."
  )
  
  rpt4 <- create_report("", font = "Arial", font_size = 12) %>%
    header_image(image_path, height = 0.5, width = 4, align = "left") %>%
    header_image(image_path, height = 0.5, width = 4, align = "center") %>%
    header_image(image_path, height = 0.5, width = 4, align = "right") %>%
    page_header(width = c(4,4,4))
  
  expect_error(
    ret <-  page_setup_html(rpt4),
    "Total width of page header 12 inches cannot be greater than content width 9 inches."
  )

  # Image
  image_path <- "data/logo.jpg"
  
  rpt5 <- create_report("", font = "Arial", font_size = 12) %>%
    header_image(image_path, height = 0.5, width = 0.8, align = "left") %>%
    header_image(image_path, height = 0.5, width = 0.8, align = "center") %>%
    header_image(image_path, height = 0.5, width = 0.8, align = "right") %>%
    page_header()
  
  rpt5$modified_path <- tempfile(fileext = ".html")
  
  ret <-  page_setup_html(rpt5)
  
  expect_equal(ret$page_template$page_header$lines, 3)
})


test_that("get_page_footer_html works as expected.", {

  rpt3 <- create_report("", font = "Arial", font_size = 12) %>%
    page_header(left= c("Hello"),
                right = paste("Right here is something that might wrap.",
                              "If it is long enough so let's make it longer",
                              "If it is long enough so let's make it longer",
                              "If it is long enough so let's make it longer")) %>%
    page_footer("Left", "Center", "Right here is something")

  rpt3 <- page_setup_html(rpt3)

  pf <- get_page_footer_html(rpt3)
  pf

  expect_equal(pf$lines, 2)
  
  # Output error as expected
  image_path <- "data/logo.jpg"
  
  rpt4 <- create_report("", font = "Arial", font_size = 12) %>%
    footer_image(image_path, height = 0.5, width = 0.8, align = "left")
  
  expect_error(
    ret <- get_page_footer_html(rpt4),
    "`page_footer` must be used when using `footer_image`."
  )
  
  rpt4 <- create_report("", font = "Arial", font_size = 12) %>%
    footer_image(image_path, height = 0.5, width = 4, align = "left") %>%
    footer_image(image_path, height = 0.5, width = 4, align = "center") %>%
    footer_image(image_path, height = 0.5, width = 4, align = "right") %>%
    page_footer(width = c(4,4,4))
  
  expect_error(
    ret <-  page_setup_html(rpt4),
    "Total width of page footer 12 inches cannot be greater than content width 9 inches."
  )
  
  # Image
  image_path <- "data/logo.jpg"
  
  rpt5 <- create_report("", font = "Arial", font_size = 12) %>%
    footer_image(image_path, height = 0.5, width = 0.8, align = "left") %>%
    footer_image(image_path, height = 0.5, width = 0.8, align = "center") %>%
    footer_image(image_path, height = 0.5, width = 0.8, align = "right") %>%
    page_footer()
  
  rpt5$modified_path <- tempfile(fileext = ".html")
  
  ret <-  page_setup_html(rpt5)
  
  expect_equal(ret$page_template$page_footer$lines, 3)
})



test_that("get_pageby_html works as expected.", {

  tbl <- create_table(mtcars) %>%
    page_by(cyl, "Cylinders:")

  rpt <- create_report("", font = "Arial", font_size = 12) %>%
    titles("Hello") %>%
    footnotes("Goodbye") %>%
    add_content(tbl)

  rpt <- page_setup_rtf(rpt)

  rpt$line_height

  res <- get_page_by_html(tbl$page_by, 6, "fork", rpt, "left")
  res

  expect_equal(res$lines, 2)
  expect_equal(res$html,
               paste0("<table style=\"text-align: left;width:6in;\">\n",
                      "<tr><td style=\"\">Cylinders:&nbsp;fork</td></tr>\n", 
                      "<tr><td style=\"\">&nbsp;</td></tr>\n</table>"))

})


test_that("get_cell_borders_html works as expected.", {
  
  expect_equal(get_cell_borders_html(1, 1, 1, 1, c("all")),
      paste0("border-top:thin solid black;border-bottom:thin solid black;",
             "border-left:thin solid black;border-right:thin solid black;"))
  
  expect_equal(get_cell_borders_html(1, 1, 1, 1, c("all"), exclude = "bottom"),
               paste0("border-top:thin solid black;",
                      "border-left:thin solid black;border-right:thin solid black;"))
  
})

test_that("page_replace_html works as expected.", {
  dat <- iris
  
  tbl <- create_table(dat, borders = "outside") %>%
    titles("Table Title: Page [pg] of [tpg]", "Second table title") %>%
    footnotes("Table footnote: Page [pg] of [tpg]", "Second table footnote")
  
  rpt <- create_report("", output_type = "html", font = "Arial",
                       font_size = 12, orientation = "landscape") %>%
    set_margins(top = 1, bottom = 1) %>%
    report_options(allow_code = T) %>%
    add_content(tbl) %>%
    add_content(tbl) %>%
    titles("Report Title: Page [pg] of [tpg]") %>%
    footnotes("Report footnote: Page [pg] of [tpg]", borders = "none") %>%
    page_header("Header: Page [pg] of [tpg]") %>%
    page_footer("Footer: Page [pg] of [tpg]")
  
  rs <- page_setup_html(rpt)
  
  ret <- page_replace_html("Report Title: Page [pg] of [tpg]", rs, "titles", 4, rs)
  
  expect_equal(ret, "Report Title: Page 5 of [tpg]")
})


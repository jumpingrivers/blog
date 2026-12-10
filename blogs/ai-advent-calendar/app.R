library(shiny)

tips <- read.csv("tips.csv")

# A function, so the date is checked on every visit.
# To test, swap in e.g. as.Date("2026-12-24")
today <- function() Sys.Date()

door_date <- function(day) {
  as.Date(sprintf("%s-12-%02d", format(today(), "%Y"), day))
}

is_unlocked <- function(day) door_date(day) <= today()

# Some doors are wider, like a cardboard calendar
wide_doors <- c(1, 4, 7, 10, 16, 18, 23)

door_button <- function(day) {
  locked <- !is_unlocked(day)
  is_today <- door_date(day) == today()
  classes <- c(
    "door",
    paste0("paper-", day %% 4),
    if (locked) "locked"
  )
  tags$li(
    class = if (day == 24) "eve-slot",
    class = if (day %in% wide_doors) "wide-slot",
    actionButton(
      inputId = paste0("door_", day),
      label = span(class = "face",
        if (is_today) span(class = "today", "Today"),
        span(class = "tag", day)
      ),
      class = paste(classes, collapse = " "),
      `aria-label` = paste0(
        day, " December",
        if (is_today) ", today",
        if (locked) " (locked)"
      ),
      `aria-disabled` = if (locked) "true"
    )
  )
}

# Privacy-enhanced YouTube embeds
youtube_embed <- "https://www.youtube-nocookie.com/embed/"

# Show a tip's source: a blog card, a video or a link
tip_source <- function(tip) {
  preview <- switch(
    tip$source_type,
    blog = a(
      class = "source-card",
      href = tip$source_url,
      img(src = tip$image, alt = ""),
      span(class = "source-site", tip$source_site),
      strong(tip$source_title),
      span(class = "source-excerpt", tip$excerpt)
    ),
    video = tagList(
      div(
        class = "source-video",
        tags$iframe(
          src = paste0(youtube_embed, tip$video_id),
          title = tip$source_title,
          allow = "encrypted-media; picture-in-picture",
          allowfullscreen = NA,
          loading = "lazy"
        )
      ),
      a(href = tip$source_url, tip$source_title)
    ),
    web = tagList(
      span(class = "source-site", tip$source_site),
      a(href = tip$source_url, tip$source_title)
    ),
    present = tagList(
      a(
        class = "present-button",
        href = tip$source_url,
        tip$source_title
      ),
      p(class = "present-terms", tip$excerpt)
    )
  )
  is_present <- tip$source_type == "present"
  heading <- if (is_present) "Your present" else "Source"
  div(class = "source", h4(heading), preview)
}

ui <- function(request) fluidPage(
  lang = "en",
  title = "AI in Production Advent Calendar",
  tags$head(
    tags$link(rel = "stylesheet", href = "advent.css"),
    tags$script(src = "advent.js")
  ),
  tags$main(
    p(class = "eyebrow", "Jumping Rivers, Christmas 2026"),
    h1("AI in Production", span("Advent Calendar")),
    div(
      class = "layout",
      tags$ul(
        class = "doors",
        `aria-label` = "Advent calendar doors",
        lapply(1:24, door_button)
      ),
      tags$section(
        class = "tip-card",
        h2("Your tip"),
        uiOutput("tip", `aria-live` = "polite")
      )
    ),
    tags$footer(
      img(
        class = "whale", src = "img/aip-whale.svg", alt = ""
      ),
      div(
        class = "conference",
        h2("AI in Production 2027"),
        p(
          "Join us in Newcastle upon Tyne for our annual",
          "conference on running AI after it ships.",
          "Spend two days with data scientists, engineers",
          "and the people who sign off AI projects,",
          "learning how teams test, monitor and govern",
          "models in production."
        ),
        p(
          "Workshops on Thursday 10 June and talks on",
          "Friday 11 June 2027, at The Catalyst. Super",
          "early bird tickets and the call for talks are",
          "open now."
        ),

        a(
          class = "button",
          href = "https://aip.jmpr.io/",
          "Find out more and book"
        )
      ),
      a(
        class = "jr-logo",
        href = "https://www.jumpingrivers.com/",
        img(src = "img/jr-logo.svg", alt = "Jumping Rivers")
      )
    )
  )
)

server <- function(input, output, session) {
  pick <- p("Pick a door to unwrap today's tip.")
  message <- reactiveVal(pick)
  # Doors this visitor has open, and whose tip is showing
  opened <- integer()
  showing <- NULL

  lapply(1:24, function(day) {
    observeEvent(input[[paste0("door_", day)]], {
      if (day %in% opened) {
        # A second click closes the door again
        opened <<- setdiff(opened, day)
        if (identical(showing, day)) {
          showing <<- NULL
          message(pick)
        }
        session$sendCustomMessage("door-closed", day)
      } else if (is_unlocked(day)) {
        opened <<- c(opened, day)
        showing <<- day
        tip <- tips[tips$day == day, ]
        message(tagList(
          h3(paste0(day, " December: ", tip$title)),
          p(tip$tip),
          tip_source(tip)
        ))
        session$sendCustomMessage("door-opened", day)
      } else {
        message(p(sprintf(
          "Door %d opens on %d December. No peeking!",
          day, day
        )))
      }
    })
  })

  output$tip <- renderUI(message())
}

shinyApp(ui, server)

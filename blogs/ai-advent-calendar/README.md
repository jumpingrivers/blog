# AI in Production advent calendar

A Shiny advent calendar with a tip for taking AI apps from demo to production behind each of its 24 doors. It goes with the blog post [24 AI in production lessons, wrapped in a Shiny advent calendar](https://www.jumpingrivers.com/blog/ai-advent-calendar-shiny/).

| File | What it does |
|---|---|
| `app.R` | The UI, the date check that keeps doors locked, and the server logic |
| `tips.csv` | The 24 tips and their sources |
| `www/advent.css` | The calendar, doors and wrapping paper |
| `www/advent.js` | Opens and closes doors in place, so keyboard focus stays put |
| `www/img/` | Bows, wrapping paper prints, the star pattern and logos |
| `manifest.json` | Lets Posit Connect Cloud deploy the app from this folder |

Try it live on [Posit Connect Cloud](https://01a2606c-8ebc-c0fe-bde6-f5c961a57b44.share.connect.posit.cloud/).

The app only needs {shiny}. To run it:

```r
shiny::runApp("blogs/ai-advent-calendar")
```

Doors open on their date in December. To see them all, change `today()` near the top of `app.R` to return `as.Date("2026-12-24")`.

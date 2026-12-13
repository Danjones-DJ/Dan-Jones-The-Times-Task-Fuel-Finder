# Project set-up

For this, I used the repo system I learned at the FT

```         
Project
├── run_all.R
├── packages.R
├── README.md
├── archive/
├── data/
├── dist/
└── R/
    ├── fuel-finder-api/
    └── existing-data/
```

### Notes on my process

#### Starting point

As I had done some prior work on the Fuel Finder API, I knew I wanted to make a map viz, since I had the Flourish boundaries lying around. I briefly considered mapping petrol prices as a raster surface, but quickly decided against it.

You'll notice in my Fuel Finder API functions I use a fixed/hard-coded 25 as the maximum number of pages, this was following a quick google search estimating around 8100+ petrol stations in the UK, as FF allows batches of up to 500 I chose 25 for longevity, though any number \> 18 would work.

#### Extending the time series with Fuel Finder

After inspecting the historic data provided, I realised it ended in September. I used my Fuel Finder functions to add the most recent prices, allowing for the production of a more complete time series.

However, because Fuel Finder only gives each station's latest price, along with the date it last changed, the weeks in my data with dates after September are constructed differently from the historic weeks, and are based on far fewer stations until the most recent weeks:

- 6 to 49 stations a week from October to mid-November
- 164 and 870 in the last two weeks of November
- 6,710 in the week of 7 December

According to documentation, stations must report price changes within 30 minutes, so an old date usually means the price hasn't changed, though some may be stations that are no longer updating. As such, the October–November points should be read as indicative rather than a robust national average. To account for this issue in the future, it could be feasible to scrape the data daily for use in creating a useful dashboard over time.

#### Why I kept it

I'd still argue this is a valid, pragmatic measure of how fuel prices have changed. Fuel Finder is the official source for the same stations: the station IDs match, with 4,620 forecourts priced in both the first and last weeks. And without it, the chart stops in September, where readers would likely take the last value as today's price. While I would've liked more time to test this further, I feel that with a methodological note flagging this it would be sufficient.

#### How each visual would be used

Each chart has a different purpose. Visual 3 would sit on a dashboard. Visual 1 would work within a story analysing this year's changes in petrol prices, as it overlays core events in the US–Iran conflict. Visual 2 would likely go in the same piece as Visual 1, or stand alone as an interactive, e.g. a 'Petrol price tracker', perhaps following on from Michael's September 2023 table. As for Visual 4, I prefer the map to the table, but for mobile design it's hard to argue in favour of an interactive map as more accessible than a table.

#### API key

Be sure to set your Fuel Finder API key to run the fuel-finder functions.

### Below I have listed the visuals including their links.

**Visual 1: Petrol price (pence) over time in Flourish**

- To view phone layout have to duplicate and edit in Flourish
- I optimised this for mobile viewing (1.777 aspect ratio / 16:9)
- It shows the price in pence with noted key events (US-Iran) overlaid
- This would not be used in a dashboard, but likely in an article analysing the why/how behind price changes
- Link: <https://public.flourish.studio/visualisation/31231440/>

**Visual 2: Map by County and Unitary Authority of fuel prices (pence) in Flourish**

- To view phone layout have to duplicate and edit in Flourish
- Also designed this while considering the mobile view
- Used a Blue-Orange palette with binned quintiles
- Interactive / toggle between unleaded petrol, super unleaded petrol, standard and premium diesel.
- Link: <https://public.flourish.studio/visualisation/31202703/>

Honourable mention: I also made a version of Visual 1 for weekly % change instead of price in pence, but quickly realised it provided minimal useful information, while also being a bit less intuitive.

**Visual 3: Datawrapper Petrol price dashboard**

- Visual style of the dashboards on <https://www.thetimes.com/data>
- Admittedly wish I had more time to learn how to add the matching annotations (e.g., green/red overlaps, text figure)
- Figures are similar, though not like-for-like DESNZ values
- Link: <https://www.datawrapper.de/_/dPYAA/>

**Visual 4: Datawrapper petrol price rankings with searchable location (postcode, county/unitary authority)**

- Similar to NHS / Houseprice, though I was unfortunately unable to capture the location/distance approach used in the team (e.g., enter postcode, then run script to find stations in 5 mile radius)
- Link: <https://www.datawrapper.de/_/k8XDW/>
- A flawed second version I made included other fuel types, but dropped rows as null values were being treated as 0 within Datawrapper (link here: <https://www.datawrapper.de/_/Nj9Mm/>)

### With more time?

With more time I'd ideally set up some error handling / catch-alls, and then would try to make it such that this runs daily and creates a time series over time which could be used in dashboards. I understand there is already a Viz for weekly road fuel prices, so maybe including this wouldn't be directly useful. I would also want to figure our how Michael made this interactive (https://www.thetimes.com/business/companies-markets/article/petrol-prices-uk-government-figures-data-cost-disparity-zqw53th5h) and reproduce, as with Fuel Finder I'm confident it could become a regularly updated dash.

Additionally, I would want to make a more granular map. Instead of shading by county/unitary authority, I'd map the individual stations, coloured by price. For something like petrol stations, I think showing the data geographically is more useful than a ranking table, because that's how people interact with them: you go to the station near you, not the one at the top of a list. Building on this, people could enter their postcode and see a longer time series for their area. If they could pick two dates, they could see how much a 50L tank of petrol would have cost them then versus now, how big the increase is, how this compares to the UK average, and how petrol compares to diesel.

### Potential pieces that these plots could link to?

- Are high fuel prices pushing people towards electric and hybrid cars?

- What else is affected when fuel prices rise? Exploring the wider knock-on effects, e.g., a full fuel-price tracker - what else moves with fuel prices?

### Use of AI note

I used Claude as an assistant during this task. I used it to review my code for errors, help write the line that prints the headline figure, tidy up `packages.R`, and check and tighten the wording and formatting of this README. I also used it to confirm the dates of the US–Iran events overlaid on Visual 1, then checked each one myself against news reports. The approach, analysis, data choices and visualisations are my own.

I am also very interested in the role of AI for data journalism, there's an idea called "Middle-Stage learning" I developed at my coaching role that I personally find very relevant to journalism.

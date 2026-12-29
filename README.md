# Data Analysis of the Dangers of Electric Bikes
Welcome to my first ever personal data science project.
<p align="center">
  <img width="600" height="400" alt="image" src="https://github.com/user-attachments/assets/70dd93a0-432b-4669-9c0d-6f22d2a7ab3c" />
</p>
<p align="right">
  <a href=https://islandinthenet.com/late-autumn-bike-ride-in-van-horne-park/>
    Source: Khürt Williams
  </a>
</p>

# Background
I grew up in a college town, and since the pandemic, electric bikes & bike-sharing services have been on the rise. In most ways, this is a beautiful thing: I love that I get to live in a place that provides fast, convenient, environmentally conscious transportation to me and my fellow citizens. However, for all of the good that comes with this technology, a lot of abuse has come with it. Seeing riders fly down the road at dangerous speeds, usually unhelmeted, is a common occurrence. Once, I saw three high schoolers sharing the same electric bike.

I wanted to test my suspicions that electric bikes truly were as dangerous as they seem, and I haven't been the first. In particular, in December of 2025, [Shannon & colleagues](https://doi.org/10.1016/j.amepre.2025.108065) studied the type and severity of injuries sustained by those using micromobility devices, things like electric bikes and scooters, in Illinois, finding "...an increased likelihood of serious injuries associated with electric micromobility device use, relative to bicycles." In 2023, the [Consumer Product Safety Commission](https://www.cpsc.gov/Newsroom/News-Releases/2024/E-Scooter-and-E-Bike-Injuries-Soar-2022-Injuries-Increased-Nearly-21) (CPSC), an American government agency that protects the public from injury and death related to "products", including micromobility devices, found that, "...injuries associated with all micromobility devices increased nearly 21% in 2022 from 2021."

I think the above sources are certainly credible and answer most of the questions one could have regarding the dangers of electric bikes. Although, I wanted to expand on a few missing subjects:
- A significant portion of people who rely on micromobility options are those who get their mobility from bike sharing services. These services often do not provide their riders with helmets. Considering this, are micromobility options inherently more dangerous than their manual counterparts, or do they seem more dangerous because their riders don't have access to helmets?
- The above sources compared the sheer number of electric bike accidents between years. This is a fine way of measuring the dangers of electric bikes, but it doesn't account for things that would increase all-cause hospital visits from year to year. For this reason, I think it's slightly more accurate to consider the _proportion_ of all hospital reports that were related to electric bikes instead of the number of reports overall.
- Neither of the above sources had access to data from 2024 and 2025, and in the case of Shannon & colleagues, only covered hospital records from Illinois.

# Data Collection
All data was collected from the [National Electronic Injury Surveillance System](https://www.cpsc.gov/Research--Statistics/NEISS-Injury-Data), (NEISS) a CPSC program that pulls records from a representative sample of American hospitals. From this database, I pulled all records from 2021, after the pandemic when electric bike sales started to [increase most rapidly](https://www.energy.gov/cmei/vehicles/articles/fotw-1321-december-18-2023-e-bike-sales-united-states-exceeded-one-million), through 2025.

I imported these data into R to be cleaned. I filtered out any records that had nothing to do with manual or electric bikes[^1], and added a few more variables to use to answer questions about the differences between manual and electric riders:
- The type of bike the rider was using, either "Manual" or "Electric".
- Whether or not a rider was wearing a helmet, either "Helmeted", "Unhelmeted", or "Other" if the presence of a helmet was inconclusive[^2].
- Whether or not the rider was under the effects of drugs and/or alcohol, either "Yes" or "No".

For the remaining variables, any variable that was not recorded or was lumped into a "Miscellaneous" category was marked as NA. These NA values were dealt with in one of two ways:
- If less than 5% of the entries in a given variable were NA, all records labelled NA within that variable were removed from the dataset. From the 57820 original values, 3394 were removed in this way.
- If the mode value of a given variable was NA, that entire variable was removed from the dataset, and would be considered separately. This was the case for two variables defining the location & helmet status of the record.
  - As I understand it, convention says this should only be done if at least half of the entries in a variable were NA. This was already true of helmet status, and was very nearly true for location (which was nearly 52% NA). I made a judgement call that it would be better to remove location from the main dataset and consider it later.
  - Note that the mode was the chosen measure of central tendency since every remaining variable in this dataset was categorical.
- All other NA values were imputed with the mode value of its respective variable. The following values were those imputed:
  - For Race, the value for "White" was imputed.
  - For Diagnosis, the value for "Fracture" was imputed.

# Analysis
All analysis was done without the assistance of AI first, and was then looked over by Claude Sonnet afterwards[^3].

Consider the first question from above: **Are micromobility options inherently more dangerous than their manual counterparts, or do they seem more dangerous because their riders don't have access to helmets?**

Let's first verify my initial assumption that electric cyclists wear helmets less often than manual cyclists.
<p align="center">
  <img width="540" height="360" alt="Difference in Sample Proportions of Helmeted Manual Cyclists and E-Cyclists" src="https://github.com/user-attachments/assets/94451183-b6b4-4231-8cb8-74710c57031b" />

  <b>Figure 1:</b> A bootstrapping distribution (n = 100,000) of the difference in sample proportions of helmeted manual and electric cyclists. 95% confidence interval denoted with a red line, point estimate denoted with magenta.
</p>

From the confidence interval above, we can estimate that, for all patients in American hospitals, the true proportion of electric cyclists that wear a helmet is 3.79% lower than the true proportion of manual cyclists that wear a helmet, and that we are 95% certain the true difference lies between 1.04% and 6.52%.

This difference may seem shockingly low, but may be explained by the types of each electric or manual cyclist that end up in the hospital. For example, consider the age of the average cyclist by bike type.

[^1]: There's a little nuance here. Each hospital record in the NEISS database is accompanied with a product code defining whatever product is related to the injury. In 2024 and 2025, electric bikes were given their own product code (5045), but for any record before 2024, all micromobility options (including things like electric scooters and mopeds) were listed under a single product code (3215). The scope of this project only focused on electric bikes, so any record tagged 3215 must have also included the words "BIKE" or "BICYCLE" in its narrative to be included in this filtered dataset.
[^2]: This was done by searching the hospital record's narrative for a few key phrases that would determine if the patient was wearing a helmet or not, such as "NO HELMET" or "NOT WEARING". This is an admittedly naive solution, and certainly led to a handful of records that weren't labelled correctly, but if such mislabeling did occur, it should make up a very small proportion of the data at large.
[^3]: This was mostly done just for practice. It may have been more effective to use AI from the start, but I figured it was more important to show off what I could do mostly unassisted. For transparency, AI was used throughout the entire project to help find specific R commands, but the majority was done by hand. It may also have been better to use a more competent AI over Claude Sonnet, but Sonnet comes with the notable benefit of being free.

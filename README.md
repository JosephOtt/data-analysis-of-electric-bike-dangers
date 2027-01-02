# Data Analysis of the Dangers of Electric Bikes
Welcome to my first ever personal data science project. Here, I'll be expanding on some existing research regarding the dangers of electric bicycles. This project is currently a work in progress.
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

I imported these data into R to be cleaned. To analyze the helmet status of these reports, I filtered out any records that had nothing to do with manual or electric bikes[^1], as well as any records that didn't specify a helmet status. I added a few more variables to use to answer questions about the differences between manual and electric riders:
- The type of bike the rider was using, either "Manual" or "Electric".
- Whether or not a rider was wearing a helmet, either "Helmeted", "Unhelmeted", or "Other" if the presence of a helmet was inconclusive[^2].
- Whether or not the rider was under the effects of drugs and/or alcohol, either "Yes" or "No".

I also changed some existing variables to make them a little more concrete for our purposes. Most notably, any patient that was released from the hospital was marked with a "good" disposition, any patient that was either kept in the hospital or died was marked with a "bad" disposition, and all other possible dispositions (ie transferred to another hospital, left the hospital without being seen, etc) were marked as "other".

Any variable that was not recorded or was lumped into a "Miscellaneous" category was marked as NA. These NA values were dealt with in one of two ways:
- If less than 5% of the entries in a given variable were NA, all records labelled NA within that variable were removed from the dataset. From the 57820 original values, 3394 were removed in this way.
- If the mode value of a given variable was NA, that entire variable was removed from the dataset, and would be considered separately. This was the case for two variables defining the location & helmet status of the record.
  - As I understand it, convention says this should only be done if at least half of the entries in a variable were NA. This was already true of helmet status, and was very nearly true for location (which was nearly 52% NA). I made a judgement call that it would be better to remove location from the main dataset and consider it later.
  - Note that the mode was the chosen measure of central tendency since every remaining variable in this dataset was categorical.
- All other NA values were imputed with the mode value of its respective variable. The following values were those imputed:
  - For Race, the value for "White" was imputed.
  - For Diagnosis, the value for "Fracture" was imputed.

For the second subject, analyzing the proportion of electric bike related reports over time, I added a new variable specifying if any given report was related to an electric bike and used this to calculate the proportion for any given year. This required much less effort than the first subject since we weren't as worried about missing values.

# Pre-AI Analysis
All analysis was done without the assistance of AI first, and was then looked over by Claude Sonnet afterwards[^3].

## Helmet Analysis
Consider the first subject from above: **Are micromobility options inherently more dangerous than their manual counterparts, or do they seem more dangerous because their riders don't have access to helmets?**

Let's first verify my initial assumption that electric cyclists wear helmets less often than manual cyclists.
<p align="center">
  <img width="540" height="360" alt="Difference in Sample Proportions of Helmeted Manual Cyclists and E-Cyclists" src="https://github.com/user-attachments/assets/64976dd9-5caf-4981-aa7f-6627d59213d1" />

  <b>Figure 1:</b> A bootstrapping distribution (n = 100,000) of the difference in sample proportions of helmeted manual and electric cyclists. 95% confidence interval denoted with red lines, point estimate denoted with pink.
</p>

From the confidence interval above, we can estimate that, for all patients in American hospitals, the true proportion of electric cyclists that wear a helmet is 3.79% lower than the true proportion of manual cyclists that wear a helmet, and that we are 95% certain the true difference lies between 1.04% and 6.52%.

So, we can be reasonably sure that, of the cyclists who go to the hospital, more manual cyclists wear helmets than electric cyclists, as predicted. However, even our upper-bound estimate of 6.52% is much lower than I'd expected. To see if this actually has a measurable effect on the safety (or lack thereof) of electric bikes, let's consider the disposition of a cyclist after a crash while holding helmet status constant. To do this, we must model disposition against bike type & helmet status:

<table align="center">
  <thead>
    <tr>
      <th></th>
      <th>Estimate</th>
      <th>Std. Error</th>
      <th>z value</th>
      <th>Pr(>|z|)</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>(Intercept)</td>
      <td>1.6444424</td>
      <td>0.03547826</td>
      <td>46.350700</td>
      <td>0.0000000000</td>
    </tr>
    <tr>
      <td>Bike_Type</td>
      <td>-0.2362779</td>
      <td>0.07034969</td>
      <td>-3.358620</td>
      <td>0.0007833262</td>
    </tr>
    <tr>
      <td>Helmeted</td>
      <td>-0.1178569</td>
      <td>0.04842907</td>
      <td>-2.433598</td>
      <td>0.0149495867</td>
    </tr>
  </tbody>
</table>
<p align="center"><b>Table 1:</b> Coefficients of logistic regression model of disposition against bike type and helmet status.</p>

From this model, we find the adjusted odds ratio of bike type to be around 0.790. In other words, even when accounting for helmet status, we predict that patients who rode an electric bicycle are roughly 21.0% more likely to have a bad disposition compared to patients who rode a manual bicycle. Creating a similar model for bike type alone, we find this change in likelihood to be roughly 20.7% when not accounting for helmet status, meaning that helmet status only accounts for around 0.3% of the danger.

## Time Analysis
Now, to explore the second subject from above, let's investigate the **proportion** of hospital cases that were related to electric bicycles over the years:
<p align="center">
  <img width="540" height="360" alt="Proportion of Electric Bike Reports Over Time" src="https://github.com/user-attachments/assets/1b820b20-09a4-4ba1-a9b4-b53e99bfd704" />
  
  <b>Figure 2:</b> Time series plot showing the proportion of all hospital records in this sample that were related to electric bicycles by year. The blue line models the change in proportion from 2021 to 2025, the red line models the change in proportion from 2021 to 2024 (extrapolated to include 2025).
</p>

We notice that, from 2021 to 2024, there is a clear, positive linear relationship between time and the mean proportion of electric bike-related hospital records (&rho; = 0.998) from this sample. However, when considering the proportion between 2024 and 2025, we notice a much sharper increase more closely resembling an exponential relationship. Certainly, we would like to show that the proportion of electric bike related hospital records has increased significantly between 2024 and 2025, but we should also explore the _rate_ at which it is increasing to see if that rate is itself significant.

This ended up being a fairly difficult problem to solve, but this was my solution: I split up the original dataset by year (2021 to 2025) and performed bootstrapping (n = 10,000) to create a sampling distribution of the proportions of each individual year. Then, from 2021 to 2024, I created three new distributions of the difference in sample proportions (henceforth called the "sample rate") between neighboring years (The proportions from 2022 minus 2021, for example). I then created a third distribution holding the average of each proportion at each index of those three earlier distributions[^4].

In all, this process yielded the following sampling distribution:
<p align="center">
  <img width="540" height="360" alt="Difference in Sample Proportions of Electric Bike Reports Between Years (2021 through 2024)" src="https://github.com/user-attachments/assets/4c2477d9-b274-4741-bd32-ca017cf2efad" />

  **Figure 3:** Sampling distribution (n = 10,000) of the difference in sample proportions of electric bike related hospital reports (sample rate) between any two years between 2021 and 2024. The pink lines denote the 95% confidence interval, the red line denotes the point estimate.
</p>

Now, we would like to find a similar sampling distribution for the sample rate between 2024 and 2025 alone: 
<p align="center">
  <img width="540" height="360" alt="Difference in Sample Proportions of Electric Bike Reports Between Years (2024 to 2025 only)" src="https://github.com/user-attachments/assets/665cca3e-5e89-4e18-ad1d-3f6120a06461" />

  **Figure 4:** Sampling distribution (n = 10,000) of the sample rate between 2024 and 2025. The red line denotes the point estimate of the rate, the pink lines denote the 95% confidence interval.
</p>

Notice that the upper bound in the sample rate from 2021 to 2024 (r* = 0.000849) is smaller than the lower bound in the sample rate from 2024 to 2025 (r* = 0.00189). So, with 95% certainty, we can say that the sample rate increased from 2024 to 2025 when compared to rates from 2021 to 2024. We still want to know exactly how much it changed:
<p align = "center">
  <img width="540" height="360" alt="Difference in Sample Rate (2024 to 2025 vs  2021 to 2024)" src="https://github.com/user-attachments/assets/97755922-c1a5-4905-a215-555b7822cc08" />

  **Figure 6:** Sampling distribution (n = 10,000) of the change in sample rate between 2024 and 2025 compared to 2021 to 2024. The pink lines denote the 95% confidence interval, the red line denotes the point estimate of this change.
</p>

# Advisory & Conclusions
From this, we can make the following conclusions:
- We estimate that electric cyclists who visit the hospital wear helmets 3.79% less often than similar manual cyclists, and we are 95% certain that the true proportion lies between 1.04% and 6.52%.
- An electric cyclist's helmet status does not significantly change the likelihood of more threatening injury relative to a manual cyclist's helmet status.
- There was a significant increase in the true proportion of hospital records that were related to electric bikes in 2025. We estimate this change to be 0.219%, and we are 95% certain that the true change is between 0.189% to 0.248%.
- There was a significant increase in the _rate_ at which the true proportion of hospital records that were related to electric bikes increased between 2024 and 2025 when compared to rates from 2021 through 2024. We estimate this rate increase to be 0.142%/year, and we are 95% certain that the true increase is between .129%/year and .175%/year.

A few important things arise from these discoveries. For one, it is still reasonable to say that bike-sharing services should be encouraged to provide their customers with helmets, since it will have some effect on the number of injuries related to electric bicycles. However, this difference is likely to be small in the face of the inherent danger that comes with these kinds of bikes, and other pursuits should be explored to make them more safe. One such solution may be "[Geofencing](https://www.govtech.com/transportation/Cities-Use-Invisible-Geofencing-to-Control-Use-of-E-Scooters.html)", using an invisible fence to limit the speed of micromobility options.

Regardless of the method, this is a situation that calls for swift action. Not only are injuries related to electric bikes on the rise, as they have been since 2021 (and earlier, although that hasn't been the subject of this project), but the rate at which these injuries are occurring seems to be accelerating even faster than before.

[^1]: There's a little nuance here. Each hospital record in the NEISS database is accompanied with a product code defining whatever product is related to the injury. In 2024 and 2025, electric bikes were given their own product code (5045), but for any record before 2024, all micromobility options (including things like electric scooters and mopeds) were listed under a single product code (3215). The scope of this project only focused on electric bikes, so any record tagged 3215 must have also included the words "BIKE" or "BICYCLE" in its narrative to be included in this filtered dataset.
[^2]: This was done by searching the hospital record's narrative for a few key phrases that would determine if the patient was wearing a helmet or not, such as "NO HELMET" or "NOT WEARING". This is an admittedly naive solution, and certainly led to a handful of records that weren't labelled correctly, but if such mislabeling did occur, it should make up a very small proportion of the data at large.
[^3]: This was mostly done just for practice. It may have been more effective to use AI from the start, but I figured it was more important to show off what I could do mostly unassisted. For transparency, AI was used throughout the entire project to help find specific R commands, but the majority was done by hand. It may also have been better to use a more competent AI over Claude Sonnet, but Sonnet comes with the notable benefit of being free.
[^4]: This may be a naive approach to this problem. For one, this is a relatively small number of repetitions for bootstrapping, but the compute time made it cumbersome to do many more. I think I would have found more success in this regard taking advantage of NumPy arrays in Python. I'm also not very excited about taking the mean of each year, finding the difference, then taking the mean again. I worry that, in taking the average of an average, I'm losing some amount of accuracy. Still, the mean of this sampling distribution is very close to the point estimate (within three significant digits), and the results are so convincing I think it may not matter.

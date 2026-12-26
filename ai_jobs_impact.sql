use AI_IMPACT_DATABASE


--DISPLAY ALL DATA
SELECT * FROM AI_Job_Market_cleaning_Final;


--1. Change-over-Time Trends
--Query 1. How is the AI job market expected to grow from 2024 to 2030, and what is the overall job growth percentage?
SELECT
SUM([Job_Openings_2024]) AS Openings_2024,
SUM([Projected_Openings_2030]) AS Openings_2030,
SUM([Projected_Openings_2030]) -
SUM([Job_Openings_2024]) AS Total_Growth,
ROUND((SUM([Projected_Openings_2030]) -
            SUM([Job_Openings_2024])
        ) * 100.0 /
        NULLIF(SUM([Job_Openings_2024]), 0),
        2
    ) AS Growth_Percentage
FROM AI_Job_Market_cleaning_Final;


--Query 2:Which locations are expected to experience the highest and lowest AI job growth by 2030?
SELECT
    Location,
    SUM([Job_Openings_2024]) AS Openings_2024,
    SUM([Projected_Openings_2030]) AS Openings_2030,
    SUM([Job_Growth]) AS Total_Growth
FROM AI_Job_Market_cleaning_Final
GROUP BY Location
ORDER BY Total_Growth DESC;


--Cumulative Analysis
--Query 3: Which job titles contribute the most to total AI job openings, and how do their cumulative openings compare?
SELECT
    [Job_Title],
    Industry,
    [Job_Openings_2024],

    SUM([Job_Openings_2024]) OVER (
        ORDER BY [Job_Openings_2024] DESC
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS Cumulative_Openings

FROM AI_Job_Market_cleaning_Final;


--Query 4: Which locations contribute the most to cumulative projected AI job openings by 2030?
WITH LocationData AS (
    SELECT
        Location,
        SUM([Projected_Openings_2030]) AS Projected_Openings
    FROM AI_Job_Market_cleaning_Final
    GROUP BY Location
)
SELECT
    Location,
    Projected_Openings,

    SUM(Projected_Openings) OVER (
        ORDER BY Projected_Openings DESC
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS Cumulative_Projected_Openings

FROM LocationData;

--3. Performance Analysis
--Query 5:Which industries are performing best in the AI job market based on job openings, average salaries, job growth, and automation risk?
SELECT
    Industry,
    COUNT(*) AS Total_Job_Roles,
    ROUND(AVG([Median_Salary_INR]), 2) AS Average_Salary,
    SUM([Job_Openings_2024]) AS Total_Openings,
    SUM([Job_Growth]) AS Total_Growth,
    ROUND(AVG([Automation_Risk]), 2) AS Average_Automation_Risk

FROM AI_Job_Market_cleaning_Final
GROUP BY Industry
ORDER BY Total_Openings DESC;


--Query 6:How does job performance differ across job statuses in terms of current openings, future opportunities, salaries, and remote work availability?
SELECT
    [Job_Status],
    COUNT(*) AS Total_Job_Roles,
    SUM([Job_Openings_2024]) AS Total_Openings,
    SUM([Projected_Openings_2030]) AS Projected_Openings,
    ROUND(AVG([Median_Salary_INR]), 2) AS Average_Salary,
    ROUND(AVG([Remote_Work_Ratio]), 2) AS Average_Remote_Work

FROM AI_Job_Market_cleaning_Final
GROUP BY [Job_Status]
ORDER BY Total_Openings DESC;

--4. Part-to-Whole Analysis
--Query 7:What percentage of the total AI job market is contributed by each industry, and which industries dominate the market?
SELECT Industry,
SUM([Job_Openings_2024]) AS Industry_Openings,
ROUND(
        SUM([Job_Openings_2024]) * 100.0 /
        NULLIF(
            SUM(SUM([Job_Openings_2024])) OVER (),
            0
        ),
        2
    ) AS Market_Share_Percentage
FROM AI_Job_Market_cleaning_Final
GROUP BY Industry
ORDER BY Market_Share_Percentage DESC;


--Query 8:What percentage of projected AI job opportunities will come from each location by 2030?
SELECT
    Location,
    SUM([Projected_Openings_2030]) AS Projected_Openings,

    ROUND(
        SUM([Projected_Openings_2030]) * 100.0 /
        NULLIF(SUM(SUM([Projected_Openings_2030])) OVER (), 0),
        2
    ) AS Market_Share_Percentage

FROM AI_Job_Market_cleaning_Final
GROUP BY Location
ORDER BY Market_Share_Percentage DESC;

--5. Data Segmentation
--Query 9:How do salary levels and job opportunities vary across different experience levels and salary categories?
SELECT
    [Experience_Level],
    [Salary_Category],
    COUNT(*) AS Total_Jobs,
    ROUND(AVG([Median_Salary_INR]), 2) AS Average_Salary,
    SUM([Job_Openings_2024]) AS Total_Openings

FROM AI_Job_Market_cleaning_Final
GROUP BY
    [Experience_Level],
    [Salary_Category]
ORDER BY
    [Experience_Level],
    Average_Salary DESC;


--Query 10:How does AI impact level relate to automation risk, job opportunities, and average salaries?
SELECT
    [AI_Impact_Level],
    [Automation_Risk_Category],
    COUNT(*) AS Total_Jobs,
    SUM([Job_Openings_2024]) AS Total_Openings,
    ROUND(AVG([Median_Salary_INR]), 2) AS Average_Salary

FROM AI_Job_Market_cleaning_Final
GROUP BY
    [AI_Impact_Level],
    [Automation_Risk_Category]
ORDER BY
    [AI_Impact_Level],
    Total_Openings DESC;


--Query 11:Which industries offer the best combination of job growth, average salary, remote work opportunities, and lower automation risk?
SELECT
    Industry,
    COUNT(*) AS Total_Job_Roles,
    SUM([Job_Openings_2024]) AS Current_Openings,
    SUM([Projected_Openings_2030]) AS Future_Openings,
    SUM([Job_Growth]) AS Total_Growth,
    ROUND(AVG([Median_Salary_INR]), 2) AS Average_Salary,
    ROUND(AVG([Automation_Risk]), 2) AS Average_Risk,
    ROUND(AVG([Remote_Work_Ratio]), 2) AS Remote_Work_Ratio

FROM AI_Job_Market_cleaning_Final
GROUP BY Industry
ORDER BY Total_Growth DESC;

--Query 12: Which job titles provide the best career opportunities based on salary, job growth, location, experience level, and automation risk?
SELECT
    [Job_Title],
    Industry,
    Location,
    [Job_Status],
    [AI_Impact_Level],
    [Experience_Level],
    [Median_Salary_INR],
    [Job_Openings_2024],
    [Projected_Openings_2030],
    [Job_Growth],
    [Automation_Risk_Category],
    [Remote_Work_Ratio]

FROM AI_Job_Market_cleaning_Final
ORDER BY
    [Job_Growth] DESC,
    [Median_Salary_INR] DESC;

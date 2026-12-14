
/*
Question: What are the most in-demand skills for data analysts?
- Identify the top 5 in-demand skills for a data analyst.
- Focus on all job postings.
- Why? Retrieves the top 5 skills with the highest demand in the French job market for Data Analyst roles, 
    providing insights into the most valuable skills for job seekers.
*/

SELECT
    skills_dim.skill_id,
    skills,
    COUNT(skills_job_dim.skill_id) AS demand_count
FROM
    job_postings_fact INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
        INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_postings_fact.job_title_short = 'Data Analyst' AND 
    job_postings_fact.job_country = 'France'
GROUP BY
    Skills,
    skills_dim.skill_id
ORDER BY 
    demand_count DESC
LIMIT 
    5

 /*Key Insights: Top 5 in-demand Data Analyst skills in France (2024)
- SQL dominates demand with 6,232 job postings, making it the most sought-after skill.
- Python ranks second with 4,516 postings, highlighting the importance of programming and data manipulation.
- Power BI (3,480) outperforms Tableau (2,953) by approximately 18%, indicating stronger demand for Microsoft's visualization tool.
- Excel remains relevant, with 2,944 postings, despite the availability of more advanced analytical tools.
- Business intelligence and visualization represent a significant part of employer demand, with both Power BI and Tableau among the top five skills.


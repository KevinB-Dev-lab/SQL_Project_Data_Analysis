/*
Question: What skills are required for the top-paying data analyst jobs?
- Use the top 10 highest-paying Data Analyst jobs from first query
- Add the specific skills required for these roles
- Why? It provides a detailed look at which high-paying jobs demand certain skills, 
    helping job seekers understand which skills to develop that align with top salaries
*/

WITH top_paying_jobs AS (
    SELECT
        job_postings_fact.job_id,
        job_title,
        name company_name,
        job_location,
        salary_year_avg
    FROM
        job_postings_fact LEFT JOIN company_dim 
            ON job_postings_fact.company_id = company_dim.company_id
    WHERE
        job_title_short = 'Data Analyst' AND 
        job_country = 'France' AND 
        salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10 
)

SELECT 
    top_paying_jobs.*,
    skills 
FROM
    skills_job_dim LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
        INNER JOIN top_paying_jobs ON skills_job_dim.job_id = top_paying_jobs.job_id

/*
Key Insights from query:
- Python dominates: required by 60% of the highest-paying roles, making it the most frequently requested skill.
- SQL remains fundamental: appearing in half of all job postings.
- Excel is still relevant: it is as frequently requested as Azure and Tableau.
- Tableau leads Power BI: 30% versus 20% within this particular sample.
- Cloud technologies are valuable: Azure and Snowflake appear among the seven most requested skills.
-Python and SQL clearly stand out as the core technical competencies.
*/


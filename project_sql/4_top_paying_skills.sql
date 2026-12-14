/*
Answer: What are the top skills based on salary?
- Look at the average salary associated with each skill for Data Analyst positions in France
- Focuses on roles with specified salaries,
- Why? It reveals how different skills impact salary levels for Data Analysts and 
    helps identify the most financially rewarding skills to acquire or improve
*/

SELECT
    skills_dim.skill_id,
    skills,
    ROUND(AVG(salary_year_avg), 0) AS average_salary
FROM
    job_postings_fact INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
        INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_postings_fact.job_title_short = 'Data Analyst'  AND
    job_postings_fact.job_country = 'France' AND
    salary_year_avg IS NOT NULL
GROUP BY
    skills,
    skills_dim.skill_id
ORDER BY 
    average_salary DESC
LIMIT 
    25

/*
- Specialized programming commands high salaries: C leads the ranking with an average annual salary of 200,000, followed by other programming languages such as C#, C++, PHP and Java.
- DevOps and infrastructure skills dominate the upper salary range: GitLab and Terraform (163,782 each), Docker and Jenkins (113,994 each) highlight the value associated with deployment, automation and infrastructure management.
- Big data technologies offer strong salary potential: Kafka (118,602) and Spark (94,001) suggest that distributed data processing capabilities are associated with higher compensation.
- Cloud computing skills are well rewarded: AWS (95,906) and BigQuery (91,121) demonstrate the salary potential associated with cloud-based data environments.
- Python remains financially attractive: With an average salary of 94,724, Python ranks among the top 25 highest-paying skills.
- Identical salary averages warrant caution: Several skills share exactly the same average salary, suggesting potential small sample sizes or overlapping job postings.
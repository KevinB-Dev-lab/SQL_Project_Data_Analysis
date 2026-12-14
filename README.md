# Data Analyst Job Market Analysis — France 🇫🇷

## Introduction

This project explores the French data analytics job market through SQL, with a focus on high-paying positions, frequently requested skills, and the relationship between skill demand and compensation. The objective is to help aspiring data analysts make informed decisions about their career paths and technical skill development.

Explore the SQL scripts in the [project_sql folder](/project_sql/).

## Background

Understanding which skills employers value is an important part of navigating the data job market. I developed this project to identify attractive employment opportunities in France and better understand the technical competencies associated with demand and higher salaries.

The dataset comes from [Luke Barousse's SQL Course](https://lukebarousse.com/sql) and includes job titles, company information, locations, salaries, and skills associated with job postings.

### Research questions

1. What are the highest-paying Data Analyst jobs in France?
2. Which skills are requested in these high-paying positions?
3. What are the most in-demand skills for Data Analysts in France?
4. Which skills are associated with the highest average salaries?
5. Which skills combine strong demand and attractive compensation across job categories in France?

## Tools Used

- **SQL:** Extracting, filtering, joining, and aggregating job market data.
- **PostgreSQL:** Managing the relational database and executing analytical queries.
- **Visual Studio Code:** Writing and organizing SQL scripts.
- **Git & GitHub:** Tracking changes and sharing the project and its findings.

## The Analysis
Each query for this project aimed at investigating specific aspects of the data analyst job market. Here’s how I approached each question:

### 1. Top-Paying Data Analyst Jobs

The first query identifies the ten highest-paying Data Analyst positions in France. Only postings with a reported average annual salary are included. A left join retrieves company names while retaining eligible postings even when company information is missing.

```sql
SELECT
    job_id,
    job_title,
    name company_name,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date
FROM
    job_postings_fact LEFT JOIN company_dim 
        ON job_postings_fact.company_id = company_dim.company_id
WHERE
    job_title_short = 'Data Analyst' AND 
    job_country = 'France' AND 
    salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC
LIMIT 10;
```

The output provides job titles, employers, locations, schedule types, posting dates, and annual salaries, allowing a comparison of the highest-paying opportunities in the dataset. Unlike a remote-only analysis, this query includes all eligible postings in France regardless of work arrangement.


![Top 10 highest-paying roles in France](project_sql\assets\1_top_paying_roles.png)

*Figure 1. Annual salaries of the ten postings returned by Query 1.*

**Key findings**

- Annual salaries range from 111,175 to 200,000, with Withings and ARCHIMED leading the ranking.
- All ten postings are full-time; five are explicitly located in Paris.
- The two highest-paying titles are Research Engineer and Data Architect, illustrating that the dataset's Data Analyst category includes adjacent occupations.
- All ten supplied postings date from 2023; the SQL itself does not filter by year.

### 2. Skills Required for Top-Paying Jobs

Using a common table expression (CTE), I isolate the ten highest-paying Data Analyst positions and connect them to the skills tables. This reveals the technical requirements associated with these roles.

```sql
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
        INNER JOIN top_paying_jobs ON skills_job_dim.job_id = top_paying_jobs.job_id;
```

![Skill frequency among the highest-paying roles](project_sql\assets\2_top_paying_roles_skills.png)

*Figure 2. Number and percentage of the ten distinct Query 2 postings mentioning each skill.*

**Key findings**

- Python leads with 8 postings (80%), followed by SQL with 6 (60%).
- Tableau appears in 4 postings (40%), Excel in 3 (30%), and Power BI in 2 (20%).
- Azure, Airflow and Kafka each appear twice, showing the presence of cloud and data engineering technologies.
- These results describe a small sample, not the entire market.

**Reproducibility note:** Queries 1 and 2 share six job IDs but return four different postings each at the tied salary of 111,175. Both queries sort only by salary before applying LIMIT 10. Adding `job_id` as a secondary sort key in both queries would make the selection deterministic. The charts preserve the supplied outputs independently.

### 3. Most In-Demand Skills for Data Analysts

To understand broader employer demand, I count skill occurrences across Data Analyst postings in France, including postings without salary information. The five most frequently requested skills are ranked in descending order.

```sql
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
    5;
```

| Rank | Skill | Demand count |
|---:|---|---:|
| 1 | SQL | 6,232 |
| 2 | Python | 4,516 |
| 3 | Power BI | 3,480 |
| 4 | Tableau | 2,953 |
| 5 | Excel | 2,944 |

**Key findings**

- **SQL** is the most requested skill, reinforcing the importance of database querying.
- **Python** ranks second, reflecting the value of programming and data manipulation.
- **Power BI** records approximately 18% more mentions than Tableau, despite Tableau leading in the top-paying sample.
- **Excel** continues to be a widely requested analytical tool.
- Business intelligence and visualization are prominent areas of employer demand.

### 4. Highest-Paying Skills

This query calculates the average annual salary associated with each skill in Data Analyst postings in France. Postings without salary information are excluded, and the 25 skills with the highest averages are returned.

```sql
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
    25;
```

| Skill | Average annual salary |
|---|---:|
| C | 200,000 |
| GitLab | 163,782 |
| Terraform | 163,782 |
| Kafka | 118,602 |
| Docker | 113,994 |
| Jenkins | 113,994 |
| C# | 111,202 |
| SharePoint | 111,175 |
| NoSQL | 111,175 |
| Neo4j | 111,175 |
| VBA | 111,175 |
| C++ | 111,175 |
| PHP | 111,175 |
| Windows | 105,300 |
| Jira | 105,000 |
| Alteryx | 105,000 |
| GitHub | 98,249 |
| SAP | 97,375 |
| Java | 96,458 |
| AWS | 95,906 |
| Python | 94,724 |
| Spark | 94,001 |
| BigQuery | 91,121 |
| Git | 89,100 |
| Ansible | 89,100 |

**Key findings**

- **Specialized programming:** C leads the salary ranking, while C#, C++, PHP, and Java also feature among higher-paying skills.
- **DevOps and infrastructure:** GitLab, Terraform, Docker, and Jenkins demonstrate the compensation associated with automation and deployment expertise.
- **Big data and cloud computing:** Kafka, Spark, AWS, and BigQuery highlight the salary potential of distributed processing and cloud-based analytics.
- **Python** combines substantial employer demand with an attractive reported average salary.

These figures represent salaries of postings mentioning each skill, not the independent salary contribution of that skill. Identical averages may reflect overlapping postings or small samples. The query does not impose a minimum sample size. Salary values are shown in the dataset's units without assuming a currency conversion.

### 5. Optimal Skills: Combining Demand and Salary

The final query brings demand and compensation together to identify skills associated with attractive salaries and recurring employer demand. It considers postings in France with reported salaries and retains skills appearing more than ten times. Results are ordered primarily by average salary and secondarily by demand count.

```sql
SELECT
    skills_dim.skill_id,
    skills,
    COUNT(job_postings_fact) AS demand_count,
    ROUND(AVG(job_postings_fact.salary_year_avg),0) AS average_salary
FROM
    job_postings_fact INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id 
WHERE
    salary_year_avg IS NOT NULL AND
    --job_title_short ='Data Analyst' AND 
    job_country = 'France'
GROUP BY
    skills_dim.skill_id, skills
HAVING
    COUNT(job_postings_fact) > 10
ORDER BY
    average_salary DESC,
    demand_count DESC
LIMIT 25;
```

**Scope and interpretation**

The Data Analyst job-title filter is commented out in this script. Consequently, this query covers all job categories in the dataset for France, rather than Data Analyst positions alone. Its demand counts also exclude postings without reported salaries, unlike Query 3.

The minimum demand threshold helps reduce the influence of very rare skills, although it does not eliminate sampling bias. The ranking is salary-first rather than a composite demand-and-salary score.

| Skill ID | Skill | Demand count | Average annual salary |
|---:|---|---:|---:|
| 96 | Airflow | 30 | 133,755 |
| 98 | Kafka | 30 | 131,490 |
| 77 | BigQuery | 14 | 128,901 |
| 57 | PostgreSQL | 11 | 126,479 |
| 76 | AWS | 51 | 124,790 |
| 59 | Elasticsearch | 14 | 124,781 |
| 8 | Go | 17 | 124,709 |
| 92 | Spark | 56 | 123,326 |
| 93 | Pandas | 13 | 121,953 |
| 97 | Hadoop | 24 | 121,072 |
| 80 | Snowflake | 23 | 119,678 |
| 214 | Docker | 36 | 118,795 |
| 3 | Scala | 29 | 118,636 |
| 2 | NoSQL | 24 | 118,467 |
| 211 | Jenkins | 24 | 118,419 |
| 213 | Kubernetes | 23 | 116,913 |
| 62 | MongoDB | 15 | 116,361 |
| 18 | MongoDB | 15 | 116,361 |
| 4 | Java | 35 | 113,777 |
| 210 | Git | 35 | 112,277 |
| 1 | Python | 137 | 110,892 |
| 81 | GCP | 28 | 109,684 |
| 0 | SQL | 111 | 107,402 |
| 5 | R | 25 | 107,383 |
| 223 | Ansible | 13 | 106,737 |

**Key findings**

- Airflow and Kafka lead the salary ranking, at 133,755 and 131,490 respectively, with 30 occurrences each.
- Python (137) and SQL (111) have the highest demand counts among the returned skills, with average salaries of 110,892 and 107,402.
- Spark (56; 123,326) and AWS (51; 124,790) combine relatively strong demand with higher average salaries.
- MongoDB appears under two skill IDs (62 and 18), each with identical results. Both rows are retained as returned; the underlying skill mapping should be checked before combining them.

## What I Learned

Through this project, I strengthened my practical SQL and analytical skills:

- **Relational querying:** Combining multiple tables using INNER JOIN and LEFT JOIN to connect job postings, employers, and skills.
- **Common table expressions:** Breaking down complex analytical problems into more readable and reusable query steps.
- **Data aggregation:** Using COUNT(), AVG(), ROUND(), GROUP BY, and HAVING to summarize demand and compensation.
- **Data filtering and ranking:** Applying WHERE, ORDER BY, and LIMIT to define relevant populations and identify leading results.
- **Analytical interpretation:** Translating business questions into SQL queries and recognizing the limitations of salary data, sample sizes, and differing analytical scopes.

## Conclusions

### Main Insights

1. **High-paying opportunities:** The ten highest-paying postings range from 111,175 to 200,000 in dataset salary units.
2. **Skills for high-paying roles:** Python and SQL stand out in the ten highest-paying positions, appearing in 80% and 60% of postings respectively.
3. **Overall demand:** SQL leads the French Data Analyst market in the dataset, followed by Python, Power BI, Tableau, and Excel.
4. **Salary potential:** Specialized programming, infrastructure, big data, and cloud technologies are associated with some of the highest average salaries.
5. **Skill development priorities:** SQL and Python provide a strong foundation based on the observed demand and high-paying job requirements. Business intelligence and cloud technologies offer complementary areas for development. Across job categories, Airflow and Kafka lead the salary-first ranking, while Python and SQL lead demand among the 25 returned rows.

### Closing Thoughts

This project allowed me to develop my SQL capabilities while gaining a clearer understanding of the French data analytics job market. The analysis demonstrates how job posting data can support more informed career decisions, from identifying attractive roles to prioritizing technical skills.

By combining foundational analytical competencies with relevant specialized technologies, aspiring Data Analysts can better align their learning priorities with employer requirements. The project also emphasizes the importance of interpreting salary and demand figures in context rather than treating them as guarantees of compensation or employment.
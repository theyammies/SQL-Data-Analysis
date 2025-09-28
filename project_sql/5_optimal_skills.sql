WITH skills_demand AS
(SELECT 
    s.skill_id,
    s.skills,
    COUNT(sj.job_id) as demand_count
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS sj ON j.job_id = sj.job_id
INNER JOIN skills_dim AS s ON sj.skill_id = s.skill_id
WHERE
    j.job_title_short LIKE '%Data Analyst'
    AND 
    j.job_location = 'Anywhere'
    AND
    j.salary_year_avg IS NOT NULL
GROUP BY 
    s.skill_id
), average_salary AS 
(SELECT 
    sj.skill_id,
    ROUND(AVG(salary_year_avg), 0) as avg_salary
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS sj ON j.job_id = sj.job_id
INNER JOIN skills_dim AS s ON sj.skill_id = s.skill_id
WHERE
    j.job_title_short LIKE '%Data Analyst'
    AND
    j.salary_year_avg IS NOT NULL
    AND j.job_location = 'Anywhere'
    
GROUP BY 
    sj.skill_id
)
SELECT 
    skills_demand.skill_id,
    skills_demand.skills,
    skills_demand.demand_count,
    average_salary.avg_salary
FROM skills_demand
INNER JOIN average_salary ON skills_demand.skill_id = average_salary.skill_id
WHERE demand_count > 40
ORDER BY avg_salary DESC, demand_count DESC
LIMIT 25;
-- Alternative approach without CTEs

SELECT 
    s.skill_id,
    s.skills,
    ROUND(AVG(j.salary_year_avg), 0) as avg_salary,
    COUNT(sj.job_id) as demand_count
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS sj ON j.job_id = sj.job_id
INNER JOIN skills_dim AS s ON sj.skill_id = s.skill_id
WHERE
    j.job_title_short LIKE '%Data Analyst'
    AND
    j.salary_year_avg IS NOT NULL
    AND j.job_location = 'Anywhere'
GROUP BY
    s.skill_id
HAVING
    COUNT(sj.job_id) > 25
ORDER BY
    avg_salary DESC,
    demand_count DESC
LIMIT 25;
import duckdb
con = duckdb.connect('my_dbt_project.duckdb')
cur = con.execute("select * from dim_customers order by total_spent desc")
print([d[0] for d in cur.description])
for row in cur.fetchall():
    print(row)


con.close()
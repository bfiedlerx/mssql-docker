## Intro

This docker image is for **Windows** MSSQL 2022 container.

If you want to run MSSQL in a Linux container, use an [official Microsoft docker image](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker?view=sql-server-ver16).

## Build an MSSQL Server in Windows Container image locally

Note that the Docker will download ~1.5GB SQL Server Developer Edition installer Image and apply a cumulative update. By default CU 21 is applied.

Build MSSQL Server 2022 with Windows 2022 Server base:

```
docker build -t mssqlserver:2022-ltsc2022 --build-arg BASE=ltsc2022 --build-arg SQL_CU_URL=<URL to the latest CU> .
```

#### Build an MSSQL Server in Windows Container image using GitHub action

Fork the repository. Go to forked repository settings => secrets => actions and create 3 secrets, pointing to your **private** Docker repository.

- REGISTRY_LOGIN_SERVER
- REGISTRY_PASSWORD
- REGISTRY_USERNAME

Go to actions, select 'Build and Push MSSQL Server Windows Docker Image' and click 'Run Workflow'.

Select the desired version of MSSQL and Windows Server base, and it should be ready in about 20 minutes.

#### How to run the container?

Run the MSSQL Server with a specific password (the default password is PleaseChangeMe!) and use your own custom MSSQL TCP port (8443).

Make sure the password adheres to the MSSQL Server [password policy](https://learn.microsoft.com/en-us/sql/relational-databases/security/password-policy?view=sql-server-ver16).

```
docker run --rm -it -p 8433:1433 -e sa_password=DictionaryNinja! mssqlserver:2022-ltsc2019
```

You can now log in to MSSQL using SQL Management Studio.

If you want to attach a database at the start of the container, you can use attach_dbs environment variable.

```
docker run --rm -it -p 8433:1433 -v c:/Temp/DataDirOnHost:c:/SqlData -e attach_dbs="[{'dbName':'Hello','dbFiles':['C:\\SqlData\\hello.mdf','C:\\SqlData\\hello_log.ldf']}]" mssqlserver:2022-ltsc2022
```
# escape=`
ARG BASE=ltsc2022
FROM mcr.microsoft.com/windows/servercore:$BASE

# Resolve Forward Link with (Invoke-WebRequest "https://go.microsoft.com/fwlink/?linkid=2344626&clcid=0x407&culture=de-de&country=de").BaseResponse.RequestMessage.RequestUri.OriginalString
ARG SQL_EXE_URL='https://download.microsoft.com/download/dea8c210-c44a-4a9d-9d80-0c81578860c5/ENU/SQLServer2025-STDDEV-x64-ENU.exe' `
    SQL_BOX_URL='https://download.microsoft.com/download/dea8c210-c44a-4a9d-9d80-0c81578860c5/ENU/SQLServer2025-STDDEV-x64-ENU.box' `
    SQL_CU_URL='https://download.microsoft.com/download/69e0b8fc-1c50-41bd-a576-b9c66b2f302a/SQLServer2025-KB5081495-x64.exe'

ENV sa_password="PleaseChangeMe!" `
    attach_dbs="[]"

SHELL ["powershell", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

COPY start.ps1 /

WORKDIR /

RUN Invoke-WebRequest -Uri $env:SQL_EXE_URL -OutFile C:\SQL.exe; `
    Invoke-WebRequest -Uri $env:SQL_BOX_URL -OutFile C:\SQL.box; `
    Start-Process -Wait -FilePath C:\SQL.exe -ArgumentList /qs, /x:setup; `
    C:\setup\setup.exe /q /ACTION=Install /INSTANCENAME=MSSQLSERVER /FEATURES=SQLEngine /UPDATEENABLED=1 /SQLSVCACCOUNT='NT AUTHORITY\NETWORK SERVICE' /SQLSYSADMINACCOUNTS='BUILTIN\ADMINISTRATORS' /TCPENABLED=1 /NPENABLED=0 /IACCEPTSQLSERVERLICENSETERMS /SQLMAXDOP=1 /SQLBACKUPDIR='C:\Server\MSSQL\Backup' /SQLUSERDBDIR='C:\Server\MSSQL\DB' /SQLUSERDBLOGDIR='C:\Server\MSSQL\DB'; `
    Remove-Item C:\SQL.exe, C:\SQL.box, C:\setup -Recurse -Force; `
    $SqlServiceName = 'MSSQLSERVER'; `
    While (!(get-service $SqlServiceName -ErrorAction SilentlyContinue)) { Start-Sleep -Seconds 5 } ; `
    Stop-Service $SqlServiceName ; `
    $SqlWriterServiceName = 'SQLWriter'; `
    Set-Service $SqlWriterServiceName -startuptype manual ; `
    Stop-Service $SqlWriterServiceName; `
    $SqlBrowserServiceName = 'SQLBrowser'; `
    Set-Service $SqlBrowserServiceName -startuptype manual ; `
    Stop-Service $SqlBrowserServiceName; `
    $SqlTelemetryName = 'SQLTELEMETRY'; `
    Set-Service $SqlTelemetryName -startuptype manual ; `
    Stop-Service $SqlTelemetryName; `
    $SqlNumber =  17; `
    Set-ItemProperty -path ('HKLM:\software\microsoft\microsoft sql server\mssql' + $SqlNumber + '.MSSQLSERVER\mssqlserver\supersocketnetlib\tcp\ipall') -Name tcpdynamicports -Value ''; `
    Set-ItemProperty -path ('HKLM:\software\microsoft\microsoft sql server\mssql' + $SqlNumber + '.MSSQLSERVER\mssqlserver\supersocketnetlib\tcp\ipall') -Name tcpport -Value 1433; `
    Set-ItemProperty -path ('HKLM:\software\microsoft\microsoft sql server\mssql' + $SqlNumber + '.MSSQLSERVER\mssqlserver\') -Name LoginMode -Value 2

RUN if (-not [string]::IsNullOrEmpty($env:SQL_CU_URL)) { `
        Write-Host ('Install CU from ' + $env:SQL_CU_URL); `
        Invoke-WebRequest -Uri $env:SQL_CU_URL -OutFile C:\SQL-CU.exe ; `
        Start-Process -Wait -FilePath C:\SQL-CU.exe -ArgumentList /qs, /x:setup; `
        C:\setup\setup.exe /q /ACTION=Patch /IAcceptSQLServerLicenseTerms /AllInstances ; `
        Remove-Item C:\SQL-CU.exe, C:\setup -Recurse -Force; }

HEALTHCHECK CMD [ "sqlcmd", "-Q", "select 1" ]

EXPOSE 1433
SHELL ["cmd", "/S", "/C"]
ENTRYPOINT ["cmd", "/S", "/C"]
CMD ["powershell", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'; c:/start.ps1 -sa_password $env:sa_password -attach_dbs \"$env:attach_dbs\" -Verbose"]

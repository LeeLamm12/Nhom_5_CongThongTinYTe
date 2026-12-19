USE ClinicDB;
CREATE USER clinic_app FOR LOGIN clinic_app;
ALTER ROLE db_datareader ADD MEMBER clinic_app;
ALTER ROLE db_datawriter ADD MEMBER clinic_app;
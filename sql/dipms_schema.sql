-- ================================
-- DIPMS - MASTER SCHEMA SCRIPT
-- Schema: SVemana.mydb
-- ================================

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS;
SET UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS;
SET FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE;
SET SQL_MODE='TRADITIONAL,ALLOW_INVALID_DATES';

-- --------------------------
-- Schema
-- --------------------------
CREATE SCHEMA IF NOT EXISTS `SVemana.mydb`;
USE `SVemana.mydb`;


-- --------------------------
-- Patient
-- --------------------------
CREATE TABLE IF NOT EXISTS `Patient` (
  `PatientID` INT NOT NULL,
  `Patient_Name` VARCHAR(45),
  `DOB` DATE,
  `Address` VARCHAR(100),
  `Phone` VARCHAR(45),
  `EmergencyContact` VARCHAR(45),
  PRIMARY KEY (`PatientID`)
) ENGINE=InnoDB;


-- --------------------------
-- Physician
-- --------------------------
CREATE TABLE IF NOT EXISTS `Physician` (
  `PhysicianID` INT NOT NULL,
  `PhysicianName` VARCHAR(100),
  `Speciality` VARCHAR(45),
  PRIMARY KEY (`PhysicianID`)
) ENGINE=InnoDB;


-- --------------------------
-- Drug
-- --------------------------
CREATE TABLE IF NOT EXISTS `Drug` (
  `DrugID` INT NOT NULL,
  `DrugName` VARCHAR(100),
  `Category` VARCHAR(100),
  `DosageForm` VARCHAR(45),
  `Common_Sideeffects` VARCHAR(45),
  PRIMARY KEY (`DrugID`)
) ENGINE=InnoDB;


-- --------------------------
-- Prescription
-- --------------------------
CREATE TABLE IF NOT EXISTS `Prescription` (
  `PrescriptionID` INT NOT NULL,
  `PatientID` INT,
  `PhysicianID` INT,
  `DrugID` INT,
  `StartDate` DATETIME,
  `EndDate` DATETIME,
  PRIMARY KEY (`PrescriptionID`),

  INDEX `fk_prescription_patient_idx` (`PatientID`),
  INDEX `fk_prescription_physician_idx` (`PhysicianID`),
  INDEX `fk_prescription_drug_idx` (`DrugID`),

  CONSTRAINT `fk_prescription_patient`
    FOREIGN KEY (`PatientID`)
    REFERENCES `Patient` (`PatientID`),

  CONSTRAINT `fk_prescription_physician`
    FOREIGN KEY (`PhysicianID`)
    REFERENCES `Physician` (`PhysicianID`),

  CONSTRAINT `fk_prescription_drug`
    FOREIGN KEY (`DrugID`)
    REFERENCES `Drug` (`DrugID`)
) ENGINE=InnoDB;


-- --------------------------
-- Drug Interaction
-- --------------------------
CREATE TABLE IF NOT EXISTS `Drug_Interaction` (
  `DrugInteractionID` INT NOT NULL,
  `Drug1_ID` INT,
  `Drug2_ID` INT,
  `Severity` VARCHAR(45),
  `Description` VARCHAR(100),
  PRIMARY KEY (`DrugInteractionID`),

  INDEX `fk_druginteraction_drug1_idx` (`Drug1_ID`),
  INDEX `fk_druginteraction_drug2_idx` (`Drug2_ID`),

  CONSTRAINT `fk_druginteraction_drug1`
    FOREIGN KEY (`Drug1_ID`)
    REFERENCES `Drug` (`DrugID`),

  CONSTRAINT `fk_druginteraction_drug2`
    FOREIGN KEY (`Drug2_ID`)
    REFERENCES `Drug` (`DrugID`)
) ENGINE=InnoDB;


-- --------------------------
-- Adverse Effects
-- --------------------------
CREATE TABLE IF NOT EXISTS `Adverse_Effects` (
  `EventID` INT NOT NULL,
  `PatientID` INT,
  `DrugID` INT,
  `EventDate` DATETIME,
  `Severity` VARCHAR(50),
  `Description` VARCHAR(100),
  PRIMARY KEY (`EventID`),

  INDEX `fk_adverse_patient_idx` (`PatientID`),
  INDEX `fk_adverse_drug_idx` (`DrugID`),

  CONSTRAINT `fk_adverse_patient`
    FOREIGN KEY (`PatientID`)
    REFERENCES `Patient` (`PatientID`),

  CONSTRAINT `fk_adverse_drug`
    FOREIGN KEY (`DrugID`)
    REFERENCES `Drug` (`DrugID`)
) ENGINE=InnoDB;


-- --------------------------
-- BloodTest
-- --------------------------
CREATE TABLE IF NOT EXISTS `BloodTest` (
  `BloodTestID` INT NOT NULL,
  `PatientID` INT NOT NULL,
  `PhysicianID` INT NOT NULL,
  `TestDate` DATETIME,
  `LDL` INT,
  `HDL` INT,
  `Triglycerides` INT,
  `Glycated` INT,
  `Cholesterol` INT,
  `HIVResult` INT,
  `Comments` VARCHAR(100),
  PRIMARY KEY (`BloodTestID`),

  INDEX `fk_bloodtest_patient_idx` (`PatientID`),
  INDEX `fk_bloodtest_physician_idx` (`PhysicianID`),

  CONSTRAINT `fk_bloodtest_patient`
    FOREIGN KEY (`PatientID`)
    REFERENCES `Patient` (`PatientID`),

  CONSTRAINT `fk_bloodtest_physician`
    FOREIGN KEY (`PhysicianID`)
    REFERENCES `Physician` (`PhysicianID`)
) ENGINE=InnoDB;


-- --------------------------
-- A1c Test
-- --------------------------
CREATE TABLE IF NOT EXISTS `A1c_Test` (
  `A1c_TestID` INT NOT NULL,
  `PatientID` INT,
  `PhysicianID` INT,
  `OrderDateTime` DATETIME,
  `RunDateTime` DATETIME,
  `Glycated` INT,
  PRIMARY KEY (`A1c_TestID`),

  INDEX `fk_a1c_patient_idx` (`PatientID`),
  INDEX `fk_a1c_physician_idx` (`PhysicianID`),

  CONSTRAINT `fk_a1c_patient`
    FOREIGN KEY (`PatientID`)
    REFERENCES `Patient` (`PatientID`),

  CONSTRAINT `fk_a1c_physician`
    FOREIGN KEY (`PhysicianID`)
    REFERENCES `Physician` (`PhysicianID`)
) ENGINE=InnoDB;


-- --------------------------
-- Reset modes
-- --------------------------
SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SE
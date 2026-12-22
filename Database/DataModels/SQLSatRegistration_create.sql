
CREATE TABLE Events (
    ID int  NOT NULL,
    Title varchar(200)  NOT NULL,
    Description varchar(1000)  NOT NULL,
    StartDate datetime  NOT NULL,
    EndDate datetime  NOT NULL,
    Capacity smallint  NOT NULL,
    Deadline datetime  NOT NULL,
    Status int  NOT NULL,
    
);

-- Table: EventRegistration
CREATE TABLE EventRegistration (
    ID int  NOT NULL PRIMARY KEY,
    EventID int  NOT NULL,
    Email VARCHAR(50) NOT NULL,
    Verified bit  NOT NULL,
    Payment numeric(4,4)  NOT NULL,
    Currency int  NOT NULL
);

-- Table: EventStatus
CREATE TABLE Status (
    ID int  NOT NULL PRIMARY KEY,
    Description VARCHAR(50)  NOT NULL,
    Active bit  NOT NULL
);

-- Table: User
CREATE TABLE Users (
    ID int  NOT NULL PRIMARY KEY,
    [NAME] varchar(100)  NOT NULL,
    email varchar(300)  NOT NULL
);


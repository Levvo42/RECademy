-- DATABASE --
CREATE DATABASE ContactTool;
GO

USE ContactTool;



-- TABLES --
CREATE TABLE Interactions
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT PK_Interactions PRIMARY KEY,

	OccuredAt		datetime2(0)		NOT NULL,
	InteractionType varchar(11)			NOT NULL,
	Direction		varchar(8)			NOT NULL,
	[Subject]		nvarchar(200)		NOT NULL,
	Notes			nvarchar(MAX)	    NULL,
	FollowUpDate    date				NULL,
	IsFollowUpDone	bit					NOT NULL,
	ApplicationId	int					NULL,
	ContactId		int					NULL,
	CompanyId		int					NULL

);

CREATE TABLE Applications
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT	PK_Applications PRIMARY KEY,

	CurriculumVitae	nvarchar(260)		NULL,
	CoverLetter		nvarchar(260)		NULL,
	[Status]		varchar(9)			NOT NULL,
	ApplicationType varchar(10)			NOT NULL, -- Ändrade från Type till ApplicationType
	Title			nvarchar(200)		NULL,
	AdUrl			nvarchar(2048)		NULL,
	Deadline		datetime2(0)		NULL,
	StartDate		date				NULL,
	EndDate			date				NULL,
	CompanyId		int					NOT NULL

);

CREATE TABLE Contacts
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT	PK_Contacts PRIMARY KEY,

	FirstName		nvarchar(50)		NOT NULL,
	LastName		nvarchar(100)		NULL,
	PrivateEmail	nvarchar(254)		NULL,
	PrivatePhone	varchar(16)			NULL,
	LinkedInUrl		nvarchar(2048)		NULL,
	DeletedAt		datetime2(0)		NULL

);

CREATE TABLE Categories
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT	PK_Categories PRIMARY KEY,

	CategoryName	nvarchar(50)		NOT NULL  -- Ändrade från Name till CategoryName

);

CREATE TABLE ContactCategories
(
	ContactId		int					NOT NULL,
	CategoryId		int					NOT NULL,
	-- Composite Key (ContactId, CategoryId)
		CONSTRAINT PK_ContactCategories PRIMARY KEY (ContactId, CategoryId)

);

CREATE TABLE Companies
(
	Id					int IDENTITY(1,1)	NOT NULL
		CONSTRAINT PK_Companies PRIMARY KEY,

	CompanyName			nvarchar(100)		NOT NULL,
	OrganizationNumber	varchar(35)			NULL,
	CompanyPhone		varchar(16)			NULL,
	DeletedAt			datetime2(0)		NULL,
	IndustryId			int					NOT NULL

);

CREATE TABLE Industries
(
	Id					int IDENTITY(1,1)		NOT NULL
		CONSTRAINT PK_Industries PRIMARY KEY,

	IndustryName		nvarchar(50)			NOT NULL,
	[Description]		nvarchar(2000)			NULL
	
);

CREATE TABLE CompanyContacts
(
	ContactId			int						NOT NULL,
	CompanyId			int						NOT NULL,
	-- Composite Key (ContactId, CompanyId)
		CONSTRAINT PK_CompanyContacts PRIMARY KEY (ContactId, CompanyId),

	JobTitle			nvarchar(100)			NULL,
	WorkEmail			nvarchar(254)			NULL,
	WorkPhone			varchar(16)				NULL,
	DeletedAt			datetime2(0)			NULL,
	WorkAddressId		int						NULL

);

CREATE TABLE Skills
(
	Id					int IDENTITY (1,1)		NOT NULL
		CONSTRAINT PK_Skills PRIMARY KEY,
	SkillType			varchar(9)				NOT NULL,
	SkillName			nvarchar(50)			NOT NULL

);

CREATE TABLE ContactSkills
(
	SkillId				int						NOT NULL,
	ContactId			int						NOT NULL,
	-- Composite Key (SkillId, ContactId)
		CONSTRAINT PK_ContactSkills PRIMARY KEY (SkillID, ContactId),
	Expertise			varchar(12)				NULL,
	[Description]		nvarchar(2000)			NULL

);

CREATE TABLE Addresses
(
	Id					int IDENTITY(1,1)		NOT NULL
		CONSTRAINT PK_Addresses PRIMARY KEY,

	StreetName			nvarchar(50)			NOT NULL,
	AdressLine2			nvarchar(100)			NULL,
	City				nvarchar(50)			NOT NULL,
	[State]				nvarchar(50)			NULL,
	PostalCode			varchar(15)				NOT NULL,
	CountryCode			char(2)					NOT NULL

);

CREATE TABLE CompanyAddresses
(
	CompanyId			int						NOT NULL,
	AddressId			int						NOT NULL,
	-- Composite Key (CompanyId, AddressId)
		CONSTRAINT PK_CompanyAddresses PRIMARY KEY (CompanyId, AddressId),
	IsVisiting			bit						NOT NULL,
	IsOfficial			bit						NOT NULL,
	DeletedAt			datetime2(0)			NULL

);

CREATE TABLE Users
(
	Id					int IDENTITY(1,1)		NOT NULL
		CONSTRAINT PK_Users PRIMARY KEY,

	FirstName			nvarchar(50)			NOT NULL,
	LastName			nvarchar(100)			NULL,
	UserEmail			nvarchar(254)			NOT NULL,
	PasswordHash		varchar(255)			NOT NULL,
	UserPhone			varchar(16)				NULL

);

CREATE TABLE UserSkills
(
	SkillId				int						NOT NULL,
	UserId				int						NOT NULL,
	-- Composite Key (SkillId, UserId)
		CONSTRAINT PK_UserSkills PRIMARY KEY (SkillId, UserId),
	Expertise			varchar(12)				NOT NULL,
	Experience			nvarchar(2000)			NULL

);

CREATE TABLE UserAddresses
(
	UserId				int						NOT NULL,
	AddressId			int						NOT NULL,
	-- Composite Key (UserId, AddressId)
		CONSTRAINT PK_UserAddresses PRIMARY KEY (UserId, AddressId),
	IsMain				bit						NOT NULL,
	DeletedAt			datetime2(0)			NULL

);










-- FOREIGN KEYS --
ALTER TABLE Interactions
	ADD CONSTRAINT FK_Interactions_Applications
		FOREIGN KEY (ApplicationId)
		REFERENCES Applications (Id),
	CONSTRAINT FK_Interactions_Contacts
		FOREIGN KEY (ContactId)
		REFERENCES Contacts (Id),
	CONSTRAINT FK_Interactions_Companies
		FOREIGN KEY (CompanyId)
		REFERENCES Companies (Id);

ALTER TABLE Applications
	ADD CONSTRAINT FK_Applications_Companies
		FOREIGN KEY (CompanyId)
		REFERENCES Companies (Id);

ALTER TABLE ContactCategories
	ADD CONSTRAINT FK_ContactCategories_Contacts
		FOREIGN KEY (ContactId)
		REFERENCES Contacts (Id),
	CONSTRAINT FK_ContactCategories_Categories
		FOREIGN KEY (CategoryId)
		REFERENCES Categories (Id);

ALTER TABLE Companies
	ADD CONSTRAINT FK_Companies_Industries
		FOREIGN KEY (IndustryId)
		REFERENCES Industries (Id);

ALTER TABLE CompanyContacts
	ADD CONSTRAINT FK_CompanyContacts_Companies
		FOREIGN KEY (CompanyId)
		REFERENCES Companies (Id),
	CONSTRAINT FK_CompanyContacts_Contacts
		FOREIGN KEY (ContactId)
		REFERENCES Contacts (Id),
	CONSTRAINT FK_CompanyContacts_CompanyAddresses
		FOREIGN KEY (CompanyId, WorkAddressId)
		REFERENCES CompanyAddresses(CompanyId, AddressId);

ALTER TABLE ContactSkills
    ADD CONSTRAINT FK_ContactSkills_Skills
        FOREIGN KEY (SkillId)
        REFERENCES Skills(Id),
	CONSTRAINT FK_ContactSkills_Contacts
        FOREIGN KEY (ContactId)
        REFERENCES Contacts(Id);

ALTER TABLE CompanyAddresses
    ADD CONSTRAINT FK_CompanyAddresses_Companies
        FOREIGN KEY (CompanyId)
        REFERENCES Companies(Id),
    CONSTRAINT FK_CompanyAddresses_Addresses
        FOREIGN KEY (AddressId)
        REFERENCES Addresses(Id);

ALTER TABLE UserSkills
    ADD CONSTRAINT FK_UserSkills_Skills
        FOREIGN KEY (SkillId)
        REFERENCES Skills(Id),
    CONSTRAINT FK_UserSkills_Users
        FOREIGN KEY (UserId)
        REFERENCES Users(Id);

ALTER TABLE UserAddresses
    ADD CONSTRAINT FK_UserAddresses_Users
        FOREIGN KEY (UserId)
        REFERENCES Users(Id),
    CONSTRAINT FK_UserAddresses_Addresses
        FOREIGN KEY (AddressId)
        REFERENCES Addresses(Id);



-- INDEXES --

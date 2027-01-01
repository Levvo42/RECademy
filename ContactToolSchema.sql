-- DATABASE --
CREATE DATABASE ContactTool;
GO

USE ContactTool;
GO


-- TABLES --
CREATE TABLE Interactions
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT PK_Interactions PRIMARY KEY,

	OccurredAt		datetime2(0)		NOT NULL
		CONSTRAINT DF_Interactions_OccurredAt DEFAULT SYSDATETIME(),

	InteractionType varchar(11)			NOT NULL
		CONSTRAINT CK_Interactions_InteractionType
		CHECK	(InteractionType IN 
					   ('Application', 
						'Email', 
						'Call', 
						'Meeting', 
						'Interview', 
						'Form')
				),

	Direction		varchar(8)			NOT NULL
		CONSTRAINT CK_Interactions_Direction
		CHECK (Direction IN ('Incoming', 'Outgoing')),

	[Subject]		nvarchar(200)		NOT NULL
		CONSTRAINT CK_Interactions_Subject CHECK (LEN([Subject]) > 0),

	Notes			nvarchar(MAX)	    NULL
		CONSTRAINT CK_Interactions_Notes CHECK (LEN([Notes]) > 0),

	FollowUpDate    date				NULL,
	IsFollowUpDone	bit					NOT NULL
		CONSTRAINT DF_Interactions_IsFollowUpDone DEFAULT 0,

	ApplicationId	int					NULL,
	ContactId		int					NULL,
	CompanyId		int					NULL,

	-- Constraint for FollowUpDate & OccurredAt 
		CONSTRAINT CK_Interactions_FollowUpDate CHECK (FollowUpDate >= CAST(OccurredAt AS date)),

	-- Constraint for ContactId & CompanyId
		CONSTRAINT CK_Interactions_ContactCompany CHECK (ContactId IS NOT NULL OR CompanyId IS NOT NULL)
		

);

CREATE TABLE Applications
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT	PK_Applications PRIMARY KEY,

	CurriculumVitae	nvarchar(260)		NULL
		CONSTRAINT CK_Applications_CurriculumVitae CHECK (LEN([CurriculumVitae]) > 0),

	CoverLetter		nvarchar(260)		NULL
		CONSTRAINT CK_Applications_CoverLetter CHECK (LEN([CoverLetter]) > 0),

	[Status]		varchar(9)			NOT NULL
		CONSTRAINT CK_Applications_Status 
		CHECK  (Status IN 
						('Applied',
						'Interview', 
						'Offered', 
						'Accepted', 
						'Rejected', 
						'Withdrawn')
				),

	ApplicationType varchar(10)			NOT NULL
		CONSTRAINT CK_Applications_ApplicationType CHECK (ApplicationType IN ('Internship', 'Job')),

	Title			nvarchar(200)		NULL
		CONSTRAINT CK_Applications_Title CHECK (LEN([Title]) > 0),

	AdUrl			nvarchar(2048)		NULL
		CONSTRAINT CK_Applications_AdUrl CHECK (AdUrl LIKE 'https://_%' OR AdUrl LIKE 'http://_%'),

	Deadline		datetime2(0)		NULL,
	StartDate		date				NULL,
	EndDate			date				NULL,
	CompanyId		int					NOT NULL,

	-- Constraint for StartDate & EndDate
		CONSTRAINT CK_Applications_EndDate CHECK (EndDate >= StartDate)

);

CREATE TABLE Contacts
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT	PK_Contacts PRIMARY KEY,

	FirstName		nvarchar(50)		NOT NULL
		CONSTRAINT CK_Contacts_FirstName CHECK (LEN([FirstName]) > 0),
		
	LastName		nvarchar(100)		NULL
		CONSTRAINT CK_Contacts_LastName CHECK (LEN([LastName]) > 0),

	PrivateEmail	nvarchar(254)		NULL
		CONSTRAINT CK_Contacts_PrivateEmail 
		CHECK (PrivateEmail LIKE '_%@_%._%' 
			   AND PrivateEmail NOT LIKE '%@%@%' 
			   AND PrivateEmail NOT LIKE '% %'),

	PrivatePhone	varchar(16)			NULL
		CONSTRAINT CK_Contacts_PrivatePhone 
		CHECK (PrivatePhone LIKE '+[1-9]%' 
			   AND PrivatePhone NOT LIKE '+%[^0-9]%'),

	LinkedInUrl		nvarchar(2048)		NULL
		CONSTRAINT CK_Contacts_LinkedInUrl CHECK (LinkedInUrl LIKE 'https://_%' OR LinkedInUrl LIKE 'http://_%'),

	DeletedAt		datetime2(0)		NULL

);

CREATE TABLE Categories
(
	Id				int IDENTITY(1,1)	NOT NULL
		CONSTRAINT	PK_Categories PRIMARY KEY,

	CategoryName	nvarchar(50)		NOT NULL
		CONSTRAINT CK_Categories_CategoryName CHECK (LEN([CategoryName]) > 0)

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

	CompanyName			nvarchar(100)		NOT NULL
				CONSTRAINT CK_Companies_CompanyName CHECK (LEN([CompanyName]) > 0),

	OrganizationNumber	varchar(35)			NULL
		CONSTRAINT CK_Companies_OrganizationNumber 
		CHECK (LEN(OrganizationNumber) > 0 
			   AND OrganizationNumber NOT LIKE '%[^A-Za-z0-9-]%'),

	CompanyPhone		varchar(16)			NULL
		CONSTRAINT CK_Companies_CompanyPhone
		CHECK (CompanyPhone LIKE '+[1-9]%' 
			   AND CompanyPhone NOT LIKE '+%[^0-9]%'),

	DeletedAt			datetime2(0)		NULL,
	IndustryId			int					NOT NULL

);

CREATE TABLE Industries
(
	Id					int IDENTITY(1,1)		NOT NULL
		CONSTRAINT PK_Industries PRIMARY KEY,

	IndustryName		nvarchar(50)			NOT NULL
		CONSTRAINT CK_Industries_IndustryName CHECK (LEN([IndustryName]) > 0),

	[Description]		nvarchar(2000)			NULL
				CONSTRAINT CK_Industries_Description CHECK (LEN([Description]) > 0)
	
);

CREATE TABLE CompanyContacts
(
	ContactId			int						NOT NULL,
	CompanyId			int						NOT NULL,
	-- Composite Key (ContactId, CompanyId)
		CONSTRAINT PK_CompanyContacts PRIMARY KEY (ContactId, CompanyId),

	JobTitle			nvarchar(100)			NULL
		CONSTRAINT CK_CompanyContacts_JobTitle CHECK (LEN([JobTitle]) > 0),

	WorkEmail			nvarchar(254)			NULL
		CONSTRAINT CK_CompanyContacts_WorkEmail
		CHECK (WorkEmail LIKE '_%@_%._%'
			   AND WorkEmail NOT LIKE '%@%@%'
			   AND WorkEmail NOT LIKE '% %'),

	WorkPhone			varchar(16)				NULL
		CONSTRAINT CK_CompanyContacts_WorkPhone
		CHECK (WorkPhone LIKE '+[1-9]%'
			   AND WorkPhone NOT LIKE '+%[^0-9]%'),

	DeletedAt			datetime2(0)			NULL,
	WorkAddressId		int						NULL

);

CREATE TABLE Skills
(
	Id					int IDENTITY (1,1)		NOT NULL
		CONSTRAINT PK_Skills PRIMARY KEY,

	SkillType			varchar(9)				NOT NULL
		CONSTRAINT CK_Skills_SkillType CHECK (SkillType IN ('Technical', 'Working')),

	SkillName			nvarchar(50)			NOT NULL
		CONSTRAINT CK_Skills_Skillname CHECK (LEN([Skillname]) > 0)

);

CREATE TABLE ContactSkills
(
	SkillId				int						NOT NULL,
	ContactId			int						NOT NULL,
	-- Composite Key (SkillId, ContactId)
		CONSTRAINT PK_ContactSkills PRIMARY KEY (SkillID, ContactId),

	Expertise			varchar(12)				NULL
		CONSTRAINT CK_ContactSkills_Expertise
		CHECK (Expertise IN ('Beginner', 
							 'Junior', 
							 'Intermediate', 
							 'Senior',
							 'Expert')
			   ),

	[Description]		nvarchar(2000)			NULL
		CONSTRAINT CK_ContactSkills_Description CHECK (LEN([Description]) > 0)


);

CREATE TABLE Addresses
(
	Id					int IDENTITY(1,1)		NOT NULL
		CONSTRAINT PK_Addresses PRIMARY KEY,

	StreetName			nvarchar(50)			NOT NULL
		CONSTRAINT CK_Addresses_StreetName CHECK (LEN([StreetName]) > 0),

	AddressLine2		nvarchar(100)			NULL
		CONSTRAINT CK_Addresses_AddressLine2 CHECK (LEN([AddressLine2]) > 0),

	City				nvarchar(50)			NOT NULL
		CONSTRAINT CK_Addresses_City CHECK (LEN([City]) > 0),

	[State]				nvarchar(50)			NULL
		CONSTRAINT CK_Addresses_State CHECK (LEN([State]) > 0),

	PostalCode			varchar(15)				NOT NULL
		CONSTRAINT CK_Addresses_PostalCode CHECK (LEN([PostalCode]) > 0),

	CountryCode			char(2)					NOT NULL
		CONSTRAINT CK_Addresses_CountryCode 
		CHECK (CountryCode LIKE '[A-Z][A-Z]' COLLATE Latin1_General_BIN)
);

CREATE TABLE CompanyAddresses
(
	CompanyId			int						NOT NULL,
	AddressId			int						NOT NULL,
	-- Composite Key (CompanyId, AddressId)
		CONSTRAINT PK_CompanyAddresses PRIMARY KEY (CompanyId, AddressId),

	IsVisiting			bit						NOT NULL
		CONSTRAINT DF_CompanyAddresses_IsVisiting DEFAULT 1,

	IsOfficial			bit						NOT NULL
		CONSTRAINT DF_CompanyAddresses_IsOfficial DEFAULT 0,

	DeletedAt			datetime2(0)			NULL

);

CREATE TABLE Users
(
	Id					int IDENTITY(1,1)		NOT NULL
		CONSTRAINT PK_Users PRIMARY KEY,

	FirstName			nvarchar(50)			NOT NULL
		CONSTRAINT CK_Users_FirstName CHECK (LEN([FirstName]) > 0),

	LastName			nvarchar(100)			NULL
		CONSTRAINT CK_Users_LastName CHECK (LEN([LastName]) > 0),

	UserEmail			nvarchar(254)			NOT NULL
		CONSTRAINT CK_Users_UserEmail
		CHECK (UserEmail LIKE '_%@_%._%' 
			   AND UserEmail NOT LIKE '%@%@%' 
			   AND UserEmail NOT LIKE '% %'),

	PasswordHash		varchar(255)			NOT NULL
		CONSTRAINT CK_Users_PasswordHash CHECK (LEN([PasswordHash]) > 0),

	UserPhone			varchar(16)				NULL
		CONSTRAINT CK_Users_UserPhone 
		CHECK (UserPhone LIKE '+[1-9]%' 
			   AND UserPhone NOT LIKE '+%[^0-9]%')

);

CREATE TABLE UserSkills
(
	SkillId				int						NOT NULL,
	UserId				int						NOT NULL,
	-- Composite Key (SkillId, UserId)
		CONSTRAINT PK_UserSkills PRIMARY KEY (SkillId, UserId),

	Expertise			varchar(12)				NOT NULL
		CONSTRAINT CK_UserSkills_Expertise 
		CHECK (Expertise IN ('Beginner', 
						  	 'Junior',
							 'Intermediate', 
							 'Senior', 
							 'Expert')
			   ),

	Experience			nvarchar(2000)			NULL
		CONSTRAINT CK_UserSkills_Experience CHECK (LEN([Experience]) > 0)

);

CREATE TABLE UserAddresses
(
	UserId				int						NOT NULL,
	AddressId			int						NOT NULL,
	-- Composite Key (UserId, AddressId)
		CONSTRAINT PK_UserAddresses PRIMARY KEY (UserId, AddressId),

	IsMain				bit						NOT NULL
		CONSTRAINT DF_UserAddresses_IsMain DEFAULT 0,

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

CREATE UNIQUE INDEX UX_Companies_OrganizationNumber
ON Companies (OrganizationNumber)
WHERE OrganizationNumber IS NOT NULL
AND DeletedAt IS NULL;

CREATE UNIQUE INDEX UX_Contacts_PrivateEmail
ON Contacts (PrivateEmail)
WHERE PrivateEmail IS NOT NULL
AND DeletedAt IS NULL;

CREATE UNIQUE INDEX UX_CompanyAddresses_Official
ON CompanyAddresses (CompanyId)
WHERE IsOfficial = 1
AND DeletedAt IS NULL;

CREATE UNIQUE INDEX UX_UserAddresses_Main
ON UserAddresses (UserId)
WHERE IsMain = 1
AND DeletedAt IS NULL;

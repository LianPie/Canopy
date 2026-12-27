IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [User] (
        [User_Id] int NOT NULL IDENTITY,
        [User_UserName] nvarchar(50) NOT NULL,
        [User_Email] nvarchar(255) NOT NULL,
        [User_Password] nvarchar(255) NOT NULL,
        [User_Nickname] nvarchar(100) NULL,
        [User_Img] nvarchar(500) NULL,
        [User_Token] nvarchar(500) NULL,
        [User_DateCreated] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        [User_LastLogin] datetime2 NULL,
        [User_Status] int NOT NULL DEFAULT 1,
        CONSTRAINT [PK_User] PRIMARY KEY ([User_Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [Group] (
        [Group_Id] int NOT NULL IDENTITY,
        [Group_Title] nvarchar(100) NOT NULL,
        [Group_Creator] int NOT NULL,
        [Group_DateCreated] datetime2 NOT NULL,
        CONSTRAINT [PK_Group] PRIMARY KEY ([Group_Id]),
        CONSTRAINT [FK_Group_User_Group_Creator] FOREIGN KEY ([Group_Creator]) REFERENCES [User] ([User_Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [Notifications] (
        [Notification_Id] int NOT NULL IDENTITY,
        [User_Id] int NOT NULL,
        [Notification_Type] int NOT NULL,
        [Notification_Payload] nvarchar(1000) NOT NULL,
        [Is_Read] bit NOT NULL,
        [Created_At] datetime2 NOT NULL,
        CONSTRAINT [PK_Notifications] PRIMARY KEY ([Notification_Id]),
        CONSTRAINT [FK_Notifications_User_User_Id] FOREIGN KEY ([User_Id]) REFERENCES [User] ([User_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [UserSecurity] (
        [UserSecurity_Id] int NOT NULL IDENTITY,
        [User_Id] int NOT NULL,
        [Failed_Login_Attempts] int NOT NULL,
        [Lockout_Until] datetime2 NULL,
        [Last_Failed_Attempt] datetime2 NULL,
        [Password_Changed_Date] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        [Two_Factor_Enabled] bit NOT NULL,
        [Two_Factor_Secret] nvarchar(255) NULL,
        [Recovery_Codes] nvarchar(max) NULL,
        [Security_Questions_Answered] bit NOT NULL,
        [Created_Date] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        [Modified_Date] datetime2 NULL DEFAULT (CURRENT_TIMESTAMP),
        CONSTRAINT [PK_UserSecurity] PRIMARY KEY ([UserSecurity_Id]),
        CONSTRAINT [FK_UserSecurity_User_User_Id] FOREIGN KEY ([User_Id]) REFERENCES [User] ([User_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [Chat] (
        [Chat_Id] int NOT NULL IDENTITY,
        [Chat_Group] int NOT NULL,
        [Chat_DateStarted] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        [Chat_IsActive] bit NOT NULL,
        CONSTRAINT [PK_Chat] PRIMARY KEY ([Chat_Id]),
        CONSTRAINT [FK_Chat_Group_Chat_Group] FOREIGN KEY ([Chat_Group]) REFERENCES [Group] ([Group_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [Project] (
        [Project_Id] int NOT NULL IDENTITY,
        [Project_Creator] int NOT NULL,
        [Project_Group] int NULL,
        [Project_Status] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Project_Title] nvarchar(50) NOT NULL,
        [Project_Description] nvarchar(255) NULL,
        [Project_DateCreated] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        [Project_Deadline] datetime2 NULL,
        CONSTRAINT [PK_Project] PRIMARY KEY ([Project_Id]),
        CONSTRAINT [FK_Project_Group] FOREIGN KEY ([Project_Group]) REFERENCES [Group] ([Group_Id]) ON DELETE SET NULL,
        CONSTRAINT [FK_Project_User] FOREIGN KEY ([Project_Creator]) REFERENCES [User] ([User_Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [UserGroups] (
        [UserGroup_Id] int NOT NULL IDENTITY,
        [User_Id] int NOT NULL,
        [Group_Id] int NOT NULL,
        [InvitedBy_Id] int NOT NULL,
        [Invited_At] datetime2 NOT NULL,
        [Joined_Date] datetime2 NULL,
        [Role_In_Group] nvarchar(50) NOT NULL,
        [Is_Active] bit NOT NULL,
        [Invitation_Status] int NOT NULL,
        CONSTRAINT [PK_UserGroups] PRIMARY KEY ([UserGroup_Id]),
        CONSTRAINT [FK_UserGroups_Group_Group_Id] FOREIGN KEY ([Group_Id]) REFERENCES [Group] ([Group_Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_UserGroups_User_InvitedBy_Id] FOREIGN KEY ([InvitedBy_Id]) REFERENCES [User] ([User_Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_UserGroups_User_User_Id] FOREIGN KEY ([User_Id]) REFERENCES [User] ([User_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [Message] (
        [Message_Id] int NOT NULL IDENTITY,
        [Message_Chat] int NOT NULL,
        [Message_User] int NOT NULL,
        [Message_Text] nvarchar(max) NULL,
        [Message_Type] nvarchar(max) NOT NULL,
        [Message_DateCreated] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        CONSTRAINT [PK_Message] PRIMARY KEY ([Message_Id]),
        CONSTRAINT [FK_Message_Chat] FOREIGN KEY ([Message_Chat]) REFERENCES [Chat] ([Chat_Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Message_User] FOREIGN KEY ([Message_User]) REFERENCES [User] ([User_Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [PlannedTask] (
        [Task_Id] int NOT NULL IDENTITY,
        [Task_Title] nvarchar(50) NOT NULL,
        [Task_Description] nvarchar(255) NULL,
        [Task_Status] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Task_Creator] int NOT NULL,
        [Task_Group] int NULL,
        [Task_Project] int NULL,
        [Task_AssignedTo] int NOT NULL,
        [Task_DateCreated] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        [Task_DeadLine] datetime2 NULL,
        CONSTRAINT [PK_PlannedTask] PRIMARY KEY ([Task_Id]),
        CONSTRAINT [FK_PlannedTask_AssignedTo] FOREIGN KEY ([Task_AssignedTo]) REFERENCES [User] ([User_Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_PlannedTask_Group] FOREIGN KEY ([Task_Group]) REFERENCES [Group] ([Group_Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_PlannedTask_Project] FOREIGN KEY ([Task_Project]) REFERENCES [Project] ([Project_Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_PlannedTask_User] FOREIGN KEY ([Task_Creator]) REFERENCES [User] ([User_Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [ProjectMember] (
        [ProjectMember_Id] int NOT NULL IDENTITY,
        [Project_Id] int NOT NULL,
        [User_Id] int NOT NULL,
        [Is_Active] bit NOT NULL DEFAULT CAST(1 AS bit),
        [Added_Date] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        CONSTRAINT [PK_ProjectMember] PRIMARY KEY ([ProjectMember_Id]),
        CONSTRAINT [FK_ProjectMember_Project] FOREIGN KEY ([Project_Id]) REFERENCES [Project] ([Project_Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_ProjectMember_User] FOREIGN KEY ([User_Id]) REFERENCES [User] ([User_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [MessageAttachments] (
        [Attachment_Id] int NOT NULL IDENTITY,
        [Message_Id] int NOT NULL,
        [File_Path] nvarchar(500) NOT NULL,
        [File_Name] nvarchar(255) NOT NULL,
        [File_Size_Bytes] nvarchar(max) NULL,
        [Mime_Type] nvarchar(100) NULL,
        [Uploaded_Date] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        CONSTRAINT [PK_MessageAttachments] PRIMARY KEY ([Attachment_Id]),
        CONSTRAINT [FK_MessageAttachment_Message] FOREIGN KEY ([Message_Id]) REFERENCES [Message] ([Message_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE TABLE [MessageSeenStatus] (
        [Message_Id] int NOT NULL,
        [User_Id] int NOT NULL,
        [Seen_Date] datetime2 NOT NULL DEFAULT (CURRENT_TIMESTAMP),
        CONSTRAINT [PK_MessageSeenStatus] PRIMARY KEY ([Message_Id], [User_Id]),
        CONSTRAINT [FK_MessageSeenStatus_Message] FOREIGN KEY ([Message_Id]) REFERENCES [Message] ([Message_Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_MessageSeenStatus_User] FOREIGN KEY ([User_Id]) REFERENCES [User] ([User_Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Chat_Chat_Group] ON [Chat] ([Chat_Group]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Group_Group_Creator] ON [Group] ([Group_Creator]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Message_Message_Chat] ON [Message] ([Message_Chat]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Message_Message_User] ON [Message] ([Message_User]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_MessageAttachments_Message_Id] ON [MessageAttachments] ([Message_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_MessageSeenStatus_User_Id] ON [MessageSeenStatus] ([User_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Notifications_User_Id] ON [Notifications] ([User_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_PlannedTask_Task_AssignedTo] ON [PlannedTask] ([Task_AssignedTo]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_PlannedTask_Task_Creator] ON [PlannedTask] ([Task_Creator]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_PlannedTask_Task_Group] ON [PlannedTask] ([Task_Group]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_PlannedTask_Task_Project] ON [PlannedTask] ([Task_Project]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Project_Project_Creator] ON [Project] ([Project_Creator]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Project_Project_Group] ON [Project] ([Project_Group]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Project_Project_Title] ON [Project] ([Project_Title]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_ProjectMember_Is_Active] ON [ProjectMember] ([Is_Active]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_ProjectMember_Unique_Project_User] ON [ProjectMember] ([Project_Id], [User_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_ProjectMember_User_Id] ON [ProjectMember] ([User_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_User_User_Email] ON [User] ([User_Email]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_User_User_UserName] ON [User] ([User_UserName]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_UserGroups_Group_Id] ON [UserGroups] ([Group_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_UserGroups_InvitedBy_Id] ON [UserGroups] ([InvitedBy_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_UserGroups_User_Id] ON [UserGroups] ([User_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_UserSecurity_User_Id] ON [UserSecurity] ([User_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_UserSecurity_UserSecurity_Id] ON [UserSecurity] ([UserSecurity_Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260625171450_InitialCreate'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260625171450_InitialCreate', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260714114523_AddChatRelationships'
)
BEGIN
    ALTER TABLE [Chat] DROP CONSTRAINT [FK_Chat_Group_Chat_Group];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260714114523_AddChatRelationships'
)
BEGIN
    DROP INDEX [IX_Chat_Chat_Group] ON [Chat];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260714114523_AddChatRelationships'
)
BEGIN
    CREATE UNIQUE INDEX [IX_Chat_Chat_Group] ON [Chat] ([Chat_Group]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260714114523_AddChatRelationships'
)
BEGIN
    ALTER TABLE [Chat] ADD CONSTRAINT [FK_Chat_Group] FOREIGN KEY ([Chat_Group]) REFERENCES [Group] ([Group_Id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260714114523_AddChatRelationships'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260714114523_AddChatRelationships', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260721172341_AddPushSubscriptions'
)
BEGIN
    CREATE TABLE [PushSubscriptions] (
        [Id] int NOT NULL IDENTITY,
        [UserId] int NOT NULL,
        [Endpoint] nvarchar(max) NOT NULL,
        [P256dh] nvarchar(max) NOT NULL,
        [Auth] nvarchar(max) NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_PushSubscriptions] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PushSubscription_User] FOREIGN KEY ([UserId]) REFERENCES [User] ([User_Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260721172341_AddPushSubscriptions'
)
BEGIN
    CREATE INDEX [IX_PushSubscriptions_UserId] ON [PushSubscriptions] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260721172341_AddPushSubscriptions'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260721172341_AddPushSubscriptions', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260728142221_AddGroupIndexes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260728142221_AddGroupIndexes', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729154512_AddTaskOccurrence'
)
BEGIN
    ALTER TABLE [PlannedTask] ADD [Recurrence] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729154512_AddTaskOccurrence'
)
BEGIN
    CREATE TABLE [TaskOccurrence] (
        [TaskOccurrence_Id] int NOT NULL IDENTITY,
        [TaskOccurrence_Task] int NOT NULL,
        [TaskOccurrence_OccurrenceDate] datetime2 NOT NULL,
        [TaskOccurrence_IsCompleted] bit NOT NULL DEFAULT CAST(1 AS bit),
        [TaskOccurrence_CompletedAt] datetime2 NULL,
        CONSTRAINT [PK_TaskOccurrence] PRIMARY KEY ([TaskOccurrence_Id]),
        CONSTRAINT [FK_PlannedTaskOccurrence_Task] FOREIGN KEY ([TaskOccurrence_Task]) REFERENCES [PlannedTask] ([Task_Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729154512_AddTaskOccurrence'
)
BEGIN
    CREATE UNIQUE INDEX [IX_TaskOccurrence_TaskOccurrence_Task_TaskOccurrence_OccurrenceDate] ON [TaskOccurrence] ([TaskOccurrence_Task], [TaskOccurrence_OccurrenceDate]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260729154512_AddTaskOccurrence'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260729154512_AddTaskOccurrence', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730072051_fixOnDeleteForTasks'
)
BEGIN
    ALTER TABLE [PlannedTask] DROP CONSTRAINT [FK_PlannedTask_Group];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730072051_fixOnDeleteForTasks'
)
BEGIN
    ALTER TABLE [PlannedTask] DROP CONSTRAINT [FK_PlannedTask_Project];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730072051_fixOnDeleteForTasks'
)
BEGIN
    ALTER TABLE [PlannedTask] ADD CONSTRAINT [FK_PlannedTask_Group] FOREIGN KEY ([Task_Group]) REFERENCES [Group] ([Group_Id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730072051_fixOnDeleteForTasks'
)
BEGIN
    ALTER TABLE [PlannedTask] ADD CONSTRAINT [FK_PlannedTask_Project] FOREIGN KEY ([Task_Project]) REFERENCES [Project] ([Project_Id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730072051_fixOnDeleteForTasks'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260730072051_fixOnDeleteForTasks', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730175435_AddTaskRecurrenceFields'
)
BEGIN
    EXEC sp_rename N'[PlannedTask].[Recurrence]', N'Task_Recurrence', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730175435_AddTaskRecurrenceFields'
)
BEGIN
    ALTER TABLE [PlannedTask] ADD [Task_IsRecurrenceEnded] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730175435_AddTaskRecurrenceFields'
)
BEGIN
    ALTER TABLE [PlannedTask] ADD [Task_RecurrenceMonthDay] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730175435_AddTaskRecurrenceFields'
)
BEGIN
    ALTER TABLE [PlannedTask] ADD [Task_RecurrenceWeekday] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730175435_AddTaskRecurrenceFields'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260730175435_AddTaskRecurrenceFields', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730180149_AddTaskRecurrenceFieldsfix'
)
BEGIN
    DECLARE @var nvarchar(max);
    SELECT @var = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[PlannedTask]') AND [c].[name] = N'Task_Recurrence');
    IF @var IS NOT NULL EXEC(N'ALTER TABLE [PlannedTask] DROP CONSTRAINT ' + @var + ';');
    ALTER TABLE [PlannedTask] ADD DEFAULT 0 FOR [Task_Recurrence];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260730180149_AddTaskRecurrenceFieldsfix'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260730180149_AddTaskRecurrenceFieldsfix', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260902102914_addEmailVerficationFields'
)
BEGIN
    DECLARE @var1 nvarchar(max);
    SELECT @var1 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[User]') AND [c].[name] = N'User_Token');
    IF @var1 IS NOT NULL EXEC(N'ALTER TABLE [User] DROP CONSTRAINT ' + @var1 + ';');
    ALTER TABLE [User] DROP COLUMN [User_Token];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260902102914_addEmailVerficationFields'
)
BEGIN
    ALTER TABLE [User] ADD [User_EmailVerificationCode] nvarchar(6) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260902102914_addEmailVerficationFields'
)
BEGIN
    ALTER TABLE [User] ADD [User_VerificationCodeExpiry] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260902102914_addEmailVerficationFields'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260902102914_addEmailVerficationFields', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261120121218_cascadeDelTaskOccurance'
)
BEGIN
    ALTER TABLE [TaskOccurrence] DROP CONSTRAINT [FK_PlannedTaskOccurrence_Task];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261120121218_cascadeDelTaskOccurance'
)
BEGIN
    ALTER TABLE [TaskOccurrence] ADD CONSTRAINT [FK_PlannedTaskOccurrence_Task] FOREIGN KEY ([TaskOccurrence_Task]) REFERENCES [PlannedTask] ([Task_Id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261120121218_cascadeDelTaskOccurance'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261120121218_cascadeDelTaskOccurance', N'10.0.10');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261227150000_OrphanMessagesOnUserDelete'
)
BEGIN
    ALTER TABLE [Message] DROP CONSTRAINT [FK_Message_User];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261227150000_OrphanMessagesOnUserDelete'
)
BEGIN
    DECLARE @var2 nvarchar(max);
    SELECT @var2 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Message]') AND [c].[name] = N'Message_User');
    IF @var2 IS NOT NULL EXEC(N'ALTER TABLE [Message] DROP CONSTRAINT ' + @var2 + ';');
    ALTER TABLE [Message] ALTER COLUMN [Message_User] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261227150000_OrphanMessagesOnUserDelete'
)
BEGIN
    ALTER TABLE [Message] ADD CONSTRAINT [FK_Message_User] FOREIGN KEY ([Message_User]) REFERENCES [User] ([User_Id]) ON DELETE SET NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261227150000_OrphanMessagesOnUserDelete'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261227150000_OrphanMessagesOnUserDelete', N'10.0.10');
END;

COMMIT;
GO


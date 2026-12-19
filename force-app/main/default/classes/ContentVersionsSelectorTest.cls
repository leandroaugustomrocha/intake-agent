@IsTest
private class ContentVersionsSelectorTest {
    @IsTest
    static void selectors_fileOwnedByUser_returnMetadataAndBytes() {
        User intakeUser = IntakeTestData.createIntakeUser();
        System.runAs(intakeUser) {
            ContentVersion version = new ContentVersion(
                Title = 'PO-4471',
                PathOnClient = 'PO-4471.pdf',
                VersionData = Blob.valueOf('%PDF-1.4 fake')
            );
            Database.insert(version, AccessLevel.USER_MODE);
            Id documentId = [
                SELECT ContentDocumentId
                FROM ContentVersion
                WHERE Id = :version.Id
                WITH USER_MODE
            ]
            .ContentDocumentId;
            Test.startTest();
            List<ContentVersion> latest = ContentVersionsSelector.newInstance()
                .selectLatestByContentDocumentIds(new Set<Id>{ documentId });
            List<ContentVersion> withData = ContentVersionsSelector.newInstance()
                .selectWithDataById(new Set<Id>{ version.Id });
            Test.stopTest();
            Assert.areEqual(1, latest.size(), 'Should find the latest version');
            Assert.areEqual('pdf', latest[0].FileExtension, 'Should read the file extension');
            Assert.areEqual('%PDF-1.4 fake', withData[0].VersionData.toString(), 'Should load the file bytes');
        }
    }
}

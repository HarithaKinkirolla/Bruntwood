/******************************************************************************
 * @name        	:   ContactUserControllerTest
 * @author      	:   Haritha Kinkirolla
 * @date        	:   20-FEB-2026
 * @description 	:   This class is the test class for ContactUserController
*******************************************************************************/
@isTest
private class ContactUserControllerTest {
    @isTest
    static void testGetUserInfoSuccess() {
        //Create a Contact with an email
        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'testuser@example.com'
        );
        insert con;

        //Create a User with the same email
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        List<User> users = new List<User>();
        for(Integer i = 0; i < 5; i++) {
            User u = new User(
                Alias = 'tuser',
                Email = 'testuser@example.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'Testing',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = p.Id,
                TimeZoneSidKey = 'America/Los_Angeles',
                UserName = 'unique_test_user_' + DateTime.now().getTime() + i + '@example.com'
            );
            users.add(u);
        }
        insert users;

        Test.startTest();
        ContactUserController.UserWrapper result = ContactUserController.getUserInfoByContactId(con.Id);
        Test.stopTest();

        Assert.areEqual(true, result.isSuccess, 'Should be successful');
        Assert.isNotNull(result.usersList, 'User list should not be null');
        Assert.areEqual(result.message, '5 user(s) found successfully for this email.');
    }

    @isTest
    static void testNoEmailOnContact() {
        // Create a contact without an email
        Contact conNoEmail = new Contact(LastName = 'NoEmail');
        insert conNoEmail;

        Test.startTest();
        ContactUserController.UserWrapper result = ContactUserController.getUserInfoByContactId(conNoEmail.Id);
        Test.stopTest();

        Assert.areEqual(false, result.isSuccess);
        Assert.isNull(result.usersList);
        Assert.areEqual('The Contact does not have an email address.', result.message);
    }

    @isTest
    static void testNoUserFound() {
        // Create contact with email that doesn't match any user
        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'NoUser',
            Email = 'notfound@example.com'
        );
        insert con;

        //Create a User with the same email
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User u = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'unique_test_user_' + DateTime.now().getTime() + '@example.com'
        );
        insert u;
        
        Test.startTest();
        ContactUserController.UserWrapper result = ContactUserController.getUserInfoByContactId(con.Id);
        Test.stopTest();

        Assert.areEqual(false, result.isSuccess);
        Assert.isTrue(result.message.contains('No user found'), 'Message should indicate no user found');
    }

    @isTest
    static void testExceptionHandling() {
        // Pass a null ID to trigger the catch block
        Test.startTest();
        ContactUserController.UserWrapper result = ContactUserController.getUserInfoByContactId(null);
        Test.stopTest();

        Assert.areEqual(false, result.isSuccess);
        Assert.isTrue(result.message.startsWith('Error:'), 'Message should start with Error');
    }
}
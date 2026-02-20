/*****************************************************************************************
 * @name        	:   ContactUserController
 * @author      	:   Haritha Kinkirolla
 * @date        	:   19-FEB-2026
 * @description 	:   This class is used to display user details on Contact Record Page
 * @testClass		:   ContactUserControllerTest
******************************************************************************************/
public with sharing class ContactUserController {
    /**
    * @description this method returms User details based on the Contact Email
    * @param Id - Contact Id from the Component
    * @return UserWrapper
    */
    @AuraEnabled(cacheable=true)
    public static UserWrapper getUserInfoByContactId(Id contactId) {
        try {
            //Get the Contact's email
            Contact con = [SELECT Email FROM Contact WHERE Id = :contactId WITH USER_MODE LIMIT 1];
            
            if (con == null || String.isBlank(con.Email)) {
                return new UserWrapper(null, 'The Contact does not have an email address.', false);
            }
            
            //Query Users and strip inaccessible fields to enforce Security
            SObjectAccessDecision securityDecision = Security.stripInaccessible(
                AccessType.READABLE, 
                [SELECT Id, Name, Email, Username, IsActive FROM User WHERE Email = :con.Email]
            );
            
            List<User> users = (List<User>) securityDecision.getRecords();
            
            if (users.isEmpty()) {
                return new UserWrapper(null, 'No user found with email: ' + con.Email, false);
            }

            return new UserWrapper(users, users.size() + ' user(s) found successfully for this email.', true);
            
        } catch (Exception e) {
            return new UserWrapper(null, 'Error: ' + e.getMessage(), false);
        }
    }
    /**
    * @description this is a wrapper class to hold the User details
    */
    public class UserWrapper {
        @AuraEnabled public List<User> usersList;
        @AuraEnabled public String message;
        @AuraEnabled public Boolean isSuccess;
        
        public UserWrapper(List<User> users, String msg, Boolean success) {
            this.usersList = users;
            this.message = msg;
            this.isSuccess = success;
        }
    }
}
import { LightningElement, api, track } from 'lwc';
import getUserInfoByContactId from '@salesforce/apex/ContactUserController.getUserInfoByContactId';

const COLUMNS = [
    { label: 'Full Name', fieldName: 'Name', type: 'text' },
    { label: 'Email Address', fieldName: 'Email', type: 'email' },
    { label: 'User Name', fieldName: 'Username', type: 'text' },
    { label: 'Active', fieldName: 'IsActive', type: 'boolean' },
    { label: 'User ID', fieldName: 'Id', type: 'text' }
];
export default class ContactUserInfo extends LightningElement {
    @api recordId;
    @track userList = [];
    @track message;
    @track isLoaded = false;
    columns = COLUMNS;

    connectedCallback() {
        if (this.recordId) {
            this.fetchUserData();
        }
    }

    fetchUserData() {
        getUserInfoByContactId({ contactId: this.recordId })
            .then(result => {
                this.isLoaded = true;
                console.log('result',result);
                if (result.usersList && result.usersList.length > 0) {
                    this.userList = [...result.usersList]; // Use spread to ensure reactivity
                     this.message = result.message;
                } else {
                    this.userList = [];
                    this.message = result.message;
                }
            })
            .catch(error => {
                this.isLoaded = true;
                this.message = 'System Error: ' + error.body.message;
            });
    }

    get hasData() {
        return this.userList && this.userList.length > 0;
    }

}
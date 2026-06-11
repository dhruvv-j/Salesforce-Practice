//myTreeGrid.js
import { LightningElement, wire, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";

import getAccountForAccounts from "@salesforce/apex/getRecords.getAccountForAccounts";

const actions = [{ label: "Edit", name: "edit_record" }];

const COLS = [
  {
    fieldName: "Name",
    label: "Account Name",
  },
  {
    fieldName: "NumberOfEmployees",
    label: "Employees",
  },
  {
    fieldName: "Phone",
    label: "Phone Number",
  },{
    fieldName: "OwnerId",
    label: "Account Owner",
  },{
    fieldName: "BillingCity",
    label: "Billing City",
  },
  {
    type: "action",
    label: "Edit Record",
    typeAttributes: {
      rowActions: actions,
      menuAlignment: "right",
    },
  },
];

export default class MyTreeGrid extends NavigationMixin(LightningElement) {
  @track myData = [];
  columns = COLS;
  error;

  @wire(getAccountForAccounts)
  wiredCases({ error, data }) {
    if (error) {
      // Handle error
      this.error = error;
    } else if (data) {
      // Process record data
      var strData = JSON.parse(JSON.stringify(data));

      strData.map((row) => {
            if (row["ChildAccounts"] && row["ChildAccounts"].length > 0) {
                row._children = row["ChildAccounts"]; // map children correctly
                delete row.ChildAccounts;
            }
            });
      this.myData = strData;
    }
  }

  handleRowAction(event) {
    const action = event.detail.action;
    const row = event.detail.row;
    switch (action.name) {
      case "edit_record":
        this[NavigationMixin.Navigate]({
          type: "standard__objectPage",
          attributes: {
            objectApiName: "Case",
            actionName: "edit",
            recordId: row.Id,
          },
        });
        break;
    }
  }
}
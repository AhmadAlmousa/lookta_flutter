# Configure seller authorization

- Doc ID: `1365`
- Category path: Open Platform / Overseas Developers / Developer's Guide / Seller Authorization
- Latest update: 2024-03-29 15:40:09
- View count at download: 18342
- Author: WB01077531
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1365

If your application needs to access Aliexpress sellers’ business data, your application needs to get the authorization from sellers, and you need to guide them to complete the flow of “using Aliexpress seller account to log in and authorize”.

## **Authorization strategy**

Aliexpress Open Platform uses OAuth 2.0 protocol for user authentication and provides different authorization strategies for different application categories, which are pre-defined for the application category that your application belongs to.

You can view the detailed authorization strategy for your application on the top section of the **Auth Management** page, including the following information:

1. Authorized Policy: The overall strategy for your application
2. Access Token Duration: The validity duration of the access token for your application
3. Refresh Token Duration: The validity duration of the refresh token (for details, refer to the OAuth Documentation (https://auth0.com/learn/refresh-tokens/))
4. Authorized Page: Whether the authorization page is displayed (Show Auth Page by default)
5. Authorized Agreement: The OAuth2.0 authorization type
6. Authorized User Limit: The maximum number of sellers who can authorize the application

### **Next step**

Follow the instructions in this documentation to complete seller authorization: Seller Authorization Introduction (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&nodeId=27493&docId=118729#/?docId=1364).


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><span style=\"color: rgb(61, 65, 69);\">If your application needs to access Aliexpress sellers’ business data, your application needs to get the authorization from sellers, and you need to guide them to complete the flow of “using Aliexpress seller account to log in and authorize”.</span></p><p><br></p><h2><strong>Authorization strategy</strong></h2><p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform uses OAuth 2.0 protocol for user authentication and provides different authorization strategies for different application categories, which are pre-defined for the application category that your application belongs to. </span></p><p><br></p><p><span style=\"color: rgb(61, 65, 69);\">You can view the detailed authorization strategy for your application on the top section of the&nbsp;</span><strong style=\"color: rgb(61, 65, 69);\">Auth Management</strong><span style=\"color: rgb(61, 65, 69);\">&nbsp;page, including the following information:</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized Policy: The overall strategy for your application</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Access Token Duration: The validity duration of the access token for your application</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Refresh Token Duration: The validity duration of the refresh token (for details, refer to the&nbsp;</span><a href=\"https://auth0.com/learn/refresh-tokens/\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"color: rgb(245, 34, 45);\">OAuth Documentation</a><span style=\"color: rgb(51, 51, 51);\">)</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized Page: Whether the authorization page is displayed (Show Auth Page by default)</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized Agreement: The OAuth2.0 authorization type</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized User Limit: The maximum number of sellers who can authorize the application</span></li></ol><p><br></p><h3><strong>Next step</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">Follow the instructions in this documentation to complete seller authorization:&nbsp;</span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&amp;nodeId=27493&amp;docId=118729#/?docId=1364\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"color: rgb(65, 131, 196);\">Seller Authorization Introduction</a><span style=\"color: rgb(61, 65, 69);\">.</span></p>",
    "cnTags": [],
    "cnTitle": "Configure seller authorization",
    "gmtModified": 1711698009000,
    "author": "WB01077531",
    "cnContent": "<p><span style=\"color: rgb(61, 65, 69);\">If your application needs to access Aliexpress sellers’ business data, your application needs to get the authorization from sellers, and you need to guide them to complete the flow of “using Aliexpress seller account to log in and authorize”.</span></p><p><br></p><h2><strong>Authorization strategy</strong></h2><p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform uses OAuth 2.0 protocol for user authentication and provides different authorization strategies for different application categories, which are pre-defined for the application category that your application belongs to. </span></p><p><br></p><p><span style=\"color: rgb(61, 65, 69);\">You can view the detailed authorization strategy for your application on the top section of the&nbsp;</span><strong style=\"color: rgb(61, 65, 69);\">Auth Management</strong><span style=\"color: rgb(61, 65, 69);\">&nbsp;page, including the following information:</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized Policy: The overall strategy for your application</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Access Token Duration: The validity duration of the access token for your application</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Refresh Token Duration: The validity duration of the refresh token (for details, refer to the&nbsp;</span><a href=\"https://auth0.com/learn/refresh-tokens/\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"color: rgb(245, 34, 45);\">OAuth Documentation</a><span style=\"color: rgb(51, 51, 51);\">)</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized Page: Whether the authorization page is displayed (Show Auth Page by default)</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized Agreement: The OAuth2.0 authorization type</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Authorized User Limit: The maximum number of sellers who can authorize the application</span></li></ol><p><br></p><h3><strong>Next step</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">Follow the instructions in this documentation to complete seller authorization:&nbsp;</span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&amp;nodeId=27493&amp;docId=118729#/?docId=1364\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"color: rgb(65, 131, 196);\">Seller Authorization Introduction</a><span style=\"color: rgb(61, 65, 69);\">.</span></p>",
    "gmtCreate": 1692085501000,
    "enTags": [],
    "parentId": 283,
    "enTitle": "Configure seller authorization",
    "id": 1365,
    "lastModified": "2024-03-29 15:40:09",
    "views": 18342
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```

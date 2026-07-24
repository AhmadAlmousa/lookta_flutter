# Error messages

- Doc ID: `1372`
- Category path: Open Platform / Overseas Developers / Developer's Guide / Error messages
- Latest update: 2023-08-15 16:11:34
- View count at download: 3273
- Author: WB01077531
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1372

All API calls will return a response, which indicates the status of the operation (either Success or Error) and optionally provides results and/or details related to the specified action.

When an API call fails, the system returns the request ID and error codes as well. There are 3 categories of common API call errors:

1. SYSTEM: API platform error
2. ISV: Business data error
3. ISP: Backend service error

## API platform error (SYSTEM errors)

The API platform errors usually occur because the request from a user does not fulfill the basic verification. When encountering such errors, check the authority, frequency and other conditions of the applications. Then, check the uploaded parameters for completeness and validity based on the API documentation.

## Business data error (ISV errors)

These errors are the result of a business logic error, these errors are caused if you do not follow the certain business rules set out by the Aliexpress Platform (e.g. product creation rules, platform policy rules, etc).

When encountering such errors, check whether the corresponding information is uploaded based on the error information. It is recommended to try again after correcting such errors. Should you still receive the error messages, please reach out to the Aliexpress Partner Seller Support to find out the business

## Backend service error (ISP errors)

The backend service errors are usually caused by the availability of API service. Please try again after some time, if the issue persists, please contact our technical support team.


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><span style=\"color: rgb(61, 65, 69);\">All API calls will return a response, which indicates the status of the operation (either Success or Error) and optionally provides results and/or details related to the specified action.</span></p><p><span style=\"color: rgb(61, 65, 69);\">When an API call fails, the system returns the request ID and error codes as well. There are 3 categories of common API call errors:</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">SYSTEM: API platform error</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">ISV: Business data error</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">ISP: Backend service error</span></li></ol><h2><span style=\"color: rgb(51, 51, 51);\">API platform error (SYSTEM errors)</span></h2><p><span style=\"color: rgb(61, 65, 69);\">The API platform errors usually occur because the request from a user does not fulfill the basic verification. When encountering such errors, check the authority, frequency and other conditions of the applications. Then, check the uploaded parameters for completeness and validity based on the API documentation.</span></p><h2><span style=\"color: rgb(51, 51, 51);\">Business data error (ISV errors)</span></h2><p><span style=\"color: rgb(61, 65, 69);\">These errors are the result of a business logic error, these errors are caused if you do not follow the certain business rules set out by the Aliexpress Platform (e.g. product creation rules, platform policy rules, etc).</span></p><p><span style=\"color: rgb(61, 65, 69);\">When encountering such errors, check whether the corresponding information is uploaded based on the error information. It is recommended to try again after correcting such errors. Should you still receive the error messages, please reach out to the Aliexpress Partner Seller Support to find out the business</span></p><h2><span style=\"color: rgb(51, 51, 51);\">Backend service error (ISP errors)</span></h2><p><span style=\"color: rgb(61, 65, 69);\">The backend service errors are usually caused by the availability of API service. Please try again after some time, if the issue persists, please contact our technical support team.</span></p>",
    "cnTags": [],
    "cnTitle": "Error messages",
    "gmtModified": 1692087094000,
    "author": "WB01077531",
    "cnContent": "<p><span style=\"color: rgb(61, 65, 69);\">All API calls will return a response, which indicates the status of the operation (either Success or Error) and optionally provides results and/or details related to the specified action.</span></p><p><span style=\"color: rgb(61, 65, 69);\">When an API call fails, the system returns the request ID and error codes as well. There are 3 categories of common API call errors:</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">SYSTEM: API platform error</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">ISV: Business data error</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">ISP: Backend service error</span></li></ol><h2><span style=\"color: rgb(51, 51, 51);\">API platform error (SYSTEM errors)</span></h2><p><span style=\"color: rgb(61, 65, 69);\">The API platform errors usually occur because the request from a user does not fulfill the basic verification. When encountering such errors, check the authority, frequency and other conditions of the applications. Then, check the uploaded parameters for completeness and validity based on the API documentation.</span></p><h2><span style=\"color: rgb(51, 51, 51);\">Business data error (ISV errors)</span></h2><p><span style=\"color: rgb(61, 65, 69);\">These errors are the result of a business logic error, these errors are caused if you do not follow the certain business rules set out by the Aliexpress Platform (e.g. product creation rules, platform policy rules, etc).</span></p><p><span style=\"color: rgb(61, 65, 69);\">When encountering such errors, check whether the corresponding information is uploaded based on the error information. It is recommended to try again after correcting such errors. Should you still receive the error messages, please reach out to the Aliexpress Partner Seller Support to find out the business</span></p><h2><span style=\"color: rgb(51, 51, 51);\">Backend service error (ISP errors)</span></h2><p><span style=\"color: rgb(61, 65, 69);\">The backend service errors are usually caused by the availability of API service. Please try again after some time, if the issue persists, please contact our technical support team.</span></p>",
    "gmtCreate": 1692087094000,
    "enTags": [],
    "parentId": 286,
    "enTitle": "Error messages",
    "id": 1372,
    "lastModified": "2023-08-15 16:11:34",
    "views": 3273
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```

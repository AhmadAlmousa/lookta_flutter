# API calling process

- Doc ID: `747`
- Category path: Linked documents
- Latest update: 2024-03-21 15:11:18
- View count at download: 2759
- Author: WB01077531
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=747

Aliexpress Open Platform APIs are called through HTTP requests. You can call the API by using the platform provided SDK (recommended), or by assembling the request with a certain format according to the Aliexpress Open Platform protocols (only if no official SDK is provided for a programming language). This section introduces how to assemble HTTP requests to call the Aliexpress APIs.

API calls require data for input and return output as the responses. The general steps for calling an API through generating HTTP requests are as follows:

1. Populate parameters and values

2. Generate signature

3. Assemble HTTP requests

4. Initiate HTTP requests

5. Get HTTP responses

6. Interpret JSON/XML responses

Refer to the sections below for detailed information about the API calling process on Aliexpress Open Platform.

1. API endpoints URLs (https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&nodeId=27493&docId=118729#/?docId=746)
2. Calling parameters (https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&nodeId=27493&docId=118729#/?docId=744)
3. Signature algorithm (https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&nodeId=27493&docId=118729#/?docId=743)
4. HTTP request sample (https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&nodeId=27493&docId=118729#/?docId=742)


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform APIs are called through HTTP requests. You can call the API by using the platform provided SDK (recommended), or by assembling the request with a certain format according to the Aliexpress Open Platform protocols (only if no official SDK is provided for a programming language). This section introduces how to assemble HTTP requests to call the Aliexpress APIs.</span></p><p><span style=\"color: rgb(61, 65, 69);\">API calls require data for input and return output as the responses. The general steps for calling an API through generating HTTP requests are as follows:</span></p><p><span style=\"color: rgb(61, 65, 69);\">1. Populate parameters and values</span></p><p><span style=\"color: rgb(61, 65, 69);\">2. Generate signature</span></p><p><span style=\"color: rgb(61, 65, 69);\">3. Assemble HTTP requests</span></p><p><span style=\"color: rgb(61, 65, 69);\">4. Initiate HTTP requests</span></p><p><span style=\"color: rgb(61, 65, 69);\">5. Get HTTP responses</span></p><p><span style=\"color: rgb(61, 65, 69);\">6. Interpret JSON/XML responses</span></p><p><span style=\"color: rgb(61, 65, 69);\">Refer to the sections below for detailed information about the API calling process on Aliexpress Open Platform.</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=746\" rel=\"noopener noreferrer\" target=\"_blank\">API endpoints URLs</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=744\" rel=\"noopener noreferrer\" target=\"_blank\">Calling parameters</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=743\" rel=\"noopener noreferrer\" target=\"_blank\">Signature algorithm</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=742\" rel=\"noopener noreferrer\" target=\"_blank\">HTTP request sample</a></li></ol>",
    "cnTags": [],
    "cnTitle": "API calling process",
    "gmtModified": 1711005078000,
    "author": "WB01077531",
    "cnContent": "<p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform APIs are called through HTTP requests. You can call the API by using the platform provided SDK (recommended), or by assembling the request with a certain format according to the Aliexpress Open Platform protocols (only if no official SDK is provided for a programming language). This section introduces how to assemble HTTP requests to call the Aliexpress APIs.</span></p><p><span style=\"color: rgb(61, 65, 69);\">API calls require data for input and return output as the responses. The general steps for calling an API through generating HTTP requests are as follows:</span></p><p><span style=\"color: rgb(61, 65, 69);\">1. Populate parameters and values</span></p><p><span style=\"color: rgb(61, 65, 69);\">2. Generate signature</span></p><p><span style=\"color: rgb(61, 65, 69);\">3. Assemble HTTP requests</span></p><p><span style=\"color: rgb(61, 65, 69);\">4. Initiate HTTP requests</span></p><p><span style=\"color: rgb(61, 65, 69);\">5. Get HTTP responses</span></p><p><span style=\"color: rgb(61, 65, 69);\">6. Interpret JSON/XML responses</span></p><p><span style=\"color: rgb(61, 65, 69);\">Refer to the sections below for detailed information about the API calling process on Aliexpress Open Platform.</span></p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=746\" rel=\"noopener noreferrer\" target=\"_blank\">API endpoints URLs</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=744\" rel=\"noopener noreferrer\" target=\"_blank\">Calling parameters</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=743\" rel=\"noopener noreferrer\" target=\"_blank\">Signature algorithm</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><a href=\"https://open.aliexpress.com/doc/doc.htm?spm=a2o9m.11193495.0.0.5a7b6ec6vZgLMs&amp;nodeId=27493&amp;docId=118729#/?docId=742\" rel=\"noopener noreferrer\" target=\"_blank\">HTTP request sample</a></li></ol>",
    "gmtCreate": 1649406383000,
    "enTags": [],
    "parentId": 187,
    "enTitle": "API calling process",
    "id": 747,
    "lastModified": "2024-03-21 15:11:18",
    "views": 2759
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```

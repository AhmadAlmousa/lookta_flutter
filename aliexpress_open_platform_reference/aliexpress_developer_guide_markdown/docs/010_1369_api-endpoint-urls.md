# API endpoint URLs

- Doc ID: `1369`
- Category path: Open Platform / Overseas Developers / Developer's Guide / Call API with HTTP request
- Latest update: 2024-03-29 15:51:37
- View count at download: 15620
- Author: WB01077531
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1369

Aliexpress Open Platform provides an online production environment. The data under the production environment are all true online data, providing limited times and authority of interface calling. The production environment shares data with the online system, and the true data of an online shop are directly influenced by the interface for writing class, so you must operate with caution.

Currently, all interfaces are divided into two categories: **System interfaces** and **Business interfaces**. And you need to choose the correct endponint to use for each type API.

**System interfaces**: Authorization relative APIs under 'System Tool' in the API documentation.

**Business interfaces**: All other APIs except system APIs which mentioned above.

1.For those business APIs: https://api-sg.aliexpress.com/sync?method={api_path}&{query}

2.For those system APIs: https://api-sg.aliexpress.com/rest{api_path}?{query}

### Notes:

1. {api_path} means the path of the specific API，{query} means the calling parameters (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&nodeId=27493&docId=118729#/?docId=1368).
2. Here to see the detail HTTP request sample (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&nodeId=27493&docId=118729#/?docId=1366).


## Chinese Content

Aliexpress Open Platform provides an online production environment. The data under the production environment are all true online data, providing limited times and authority of interface calling. The production environment shares data with the online system, and the true data of an online shop are directly influenced by the interface for writing class, so you must operate with caution.

Currently, all interfaces are divided into two categories: **System interfaces** and **Business interfaces**. And you need to choose the correct endponint to use for each type API.

**System interfaces**: Authorization relative APIs under 'System Tool' in the API documentation.

**Business interfaces**: All other APIs except system APIs which mentioned above.

1.For those business APIs: https://api-sg.aliexpress.com/sync?method={api_path}&{query}

2.For those system APIs: https://api-sg.aliexpress.com/rest{api_path}?{query}

### Notes:

1. {api_path} means the path of the specific API，{query} means the calling parameters (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&nodeId=27493&docId=118729#/?docId=1368).
2. Here to see the detail HTTP request sample (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&nodeId=27493&docId=118729#/?docId=1366).


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform provides an online production environment. The data under the production environment are all true online data, providing limited times and authority of interface calling. The production environment shares data with the online system, and the true data of an online shop are directly influenced by the interface for writing class, so you must operate with caution.</span></p><p><br></p><p>Currently, all interfaces are divided into two categories: <strong>System interfaces</strong> and <strong>Business interfaces</strong>. And you need to choose the correct endponint to use for each type API.</p><p><br></p><p><strong>System interfaces</strong>: Authorization relative APIs under 'System Tool' in the API documentation.</p><p><strong>Business interfaces</strong>: All other APIs except system APIs which mentioned above.</p><p><br></p><p><span style=\"color: rgb(61, 65, 69);\">1.For those </span>business<span style=\"color: rgb(61, 65, 69);\"> APIs: </span><span style=\"color: rgb(0, 102, 204);\">https://api-sg.aliexpress.com/sync?method={api_path}&amp;{query}</span></p><p><span style=\"color: rgb(61, 65, 69);\">2.For those </span>system<span style=\"color: rgb(61, 65, 69);\"> APIs: </span><span style=\"color: rgb(0, 102, 204);\">https://api-sg.aliexpress.com/rest{api_path}?{query}</span></p><p><br></p><h3>Notes:</h3><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 14px; color: rgb(31, 38, 51);\">{api_path} means the path of the specific API，{query} means the </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&amp;nodeId=27493&amp;docId=118729#/?docId=1368\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 14px;\">calling parameters</a><span style=\"font-size: 14px; color: rgb(31, 38, 51);\">.</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 14px;\">Here to see the detail </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&amp;nodeId=27493&amp;docId=118729#/?docId=1366\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 14px;\">HTTP request sample</a><span style=\"font-size: 14px;\">.</span></li></ol>",
    "cnTags": [],
    "cnTitle": "API endpoint URLs",
    "gmtModified": 1711698697000,
    "author": "WB01077531",
    "cnContent": "<p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform provides an online production environment. The data under the production environment are all true online data, providing limited times and authority of interface calling. The production environment shares data with the online system, and the true data of an online shop are directly influenced by the interface for writing class, so you must operate with caution.</span></p><p><br></p><p><span style=\"color: rgb(61, 65, 69);\">Currently, all interfaces are divided into two categories: </span><strong>System interfaces</strong> and <strong>Business interfaces</strong>. And you need to choose the correct endponint to use for each type API.</p><p><br></p><p><strong>System interfaces</strong>: Authorization relative APIs under 'System Tool' in the API documentation.</p><p><strong>Business interfaces</strong>: All other APIs except system APIs which mentioned above.</p><p><br></p><p><span style=\"color: rgb(61, 65, 69);\">1.For those </span>business<span style=\"color: rgb(61, 65, 69);\"> APIs: </span><span style=\"color: rgb(0, 102, 204);\">https://api-sg.aliexpress.com/sync?method={api_path}&amp;{query}</span></p><p><span style=\"color: rgb(61, 65, 69);\">2.For those </span>system<span style=\"color: rgb(61, 65, 69);\"> APIs: </span><span style=\"color: rgb(0, 102, 204);\">https://api-sg.aliexpress.com/rest{api_path}?{query}</span></p><p><br></p><h3>Notes:</h3><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(31, 38, 51); font-size: 14px;\">{api_path} means the path of the specific API，{query} means the </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&amp;nodeId=27493&amp;docId=118729#/?docId=1368\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 14px;\">calling parameters</a><span style=\"color: rgb(31, 38, 51); font-size: 14px;\">.</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"font-size: 14px;\">Here to see the detail </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.628459b2pdm9Xj&amp;nodeId=27493&amp;docId=118729#/?docId=1366\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"font-size: 14px;\">HTTP request sample</a><span style=\"font-size: 14px;\">.</span></li></ol>",
    "gmtCreate": 1692086969000,
    "enTags": [],
    "parentId": 284,
    "enTitle": "API endpoint URLs",
    "id": 1369,
    "lastModified": "2024-03-29 15:51:37",
    "views": 15620
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```

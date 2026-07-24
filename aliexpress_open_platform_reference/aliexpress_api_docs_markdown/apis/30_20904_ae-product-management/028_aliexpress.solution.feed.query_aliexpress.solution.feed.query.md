# aliexpress.solution.feed.query

- Category: AE-Product Management (20904)
- Path: `aliexpress.solution.feed.query`
- Method: `GET/POST`
- Doc ID: `766`
- Latest update: 2022-04-12 10:40:12
- View count at download: 1791
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20904&path=aliexpress.solution.feed.query&methodType=GET%2FPOST

## Description

API for query the execution result of feed.


## Endpoint Parameters

_None documented._


## Common Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| app_key | String | Yes | Unique app ID issued by AE Open Platform console when you apply for an app category |
| timestamp | String | Yes | The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time |
| access_token | String | Yes | API interface call credentials |
| sign_method | String | Yes | The HMAC hash algorithm you are using to calculate your signature |
| sign | String | Yes | Part of the authentication process that is used for identifying and verifying who is sending a request (click here (https://developers.aliexpress.com/doc.htm?docId=107468&docType=1) for details) |


## Request Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| job_id | Number | No | job id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| job_id | Number | No | job id |
| success_item_count | Number | No | Count of successful items after executed under this job |
| result_list | Object[] | No | Result list after all the item_content,which were previously submitted through API:aliexpress.solution.feed.submit, have been executed , including both successful and unsuccessful items. |
| &nbsp;&nbsp;&nbsp;item_execution_result | String | No | Execution result of each item |
| &nbsp;&nbsp;&nbsp;item_content_id | String | No | Corresponding to the item_content_id defined by the seller when invoking the API: aliexpress.solution.feed.submit |
| total_item_count | Number | No | Count of total items under this job |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_solution_feed_query_response": {
 "job_id": "200000000060054475",
 "success_item_count": "1",
 "result_list": [
 {
 "item_content_id": "A00000000Y1",
 "item_execution_result": "{\"productId\":33030372006,\"success\":true}"
 }
 ],
 "total_item_count": "1"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "job_id": "200000000060054475",
 "success_item_count": "1",
 "result_list": [
 {
 "item_content_id": "A00000000Y1",
 "item_execution_result": "{\"productId\":33030372006,\"success\":true}"
 }
 ],
 "total_item_count": "1",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "job_id",
      "demo": "200000000060054475",
      "required": false,
      "paramType": "2",
      "mappingValue": "result->job_id",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 2612410,
      "apiId": "209013",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "jobId",
      "parentId": 2612408,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"job id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "success_item_count",
      "demo": "1",
      "required": false,
      "paramType": "2",
      "mappingValue": "result->success_item_count",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 2612411,
      "apiId": "209013",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "successItemNum",
      "parentId": 2612408,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"Count of successful items after executed under this job\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "3",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result_list",
      "demo": "",
      "required": false,
      "paramType": "9",
      "mappingValue": "result->result_list",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "item_execution_result",
          "demo": "{\"productId\":33030372006,\"success\":true}",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->item_execution_result",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 2612416,
          "apiId": "209013",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "content",
          "parentId": 2612415,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Execution result of each item\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "item_content_id",
          "demo": "A00000000Y1",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->item_content_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 2612417,
          "apiId": "209013",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "itemContentId",
          "parentId": 2612415,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Corresponding to the item_content_id defined by the seller when invoking the API: aliexpress.solution.feed.submit\"}]"
        }
      ],
      "maxListSize": "",
      "id": 2612415,
      "apiId": "209013",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "itemExecuteResultList",
      "parentId": 2612408,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.List<com.aliexpress.spain.feed.dto.response.SingleItemResponseDTO>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"Result list after all the item_content,which were previously submitted through API:aliexpress.solution.feed.submit, have been executed , including both successful and unsuccessful items.\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "total_item_count",
      "demo": "1",
      "required": false,
      "paramType": "2",
      "mappingValue": "result->total_item_count",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 2612418,
      "apiId": "209013",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "totalItemNum",
      "parentId": 2612408,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"Count of total items under this job\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "job_id",
      "demo": "200000000060054475",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 2612403,
      "apiId": "209013",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "jobId",
      "parentId": 2612402,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"job id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.solution.feed.query\");\nrequest.addApiParameter(\"job_id\", \"200000000060054475\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.solution.feed.query');\n$request->addApiParam('job_id','200000000060054475');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.solution.feed.query\");\nrequest.AddApiParameter(\"job_id\", \"200000000060054475\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.solution.feed.query')\nrequest.add_api_parameter(\"job_id\", \"200000000060054475\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.solution.feed.query')\nrequest.add_api_param('job_id', '200000000060054475')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.solution.feed.query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814594644' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'job_id=200000000060054475' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 671,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_solution_feed_query_response\": {\n    \"job_id\": \"200000000060054475\",\n    \"success_item_count\": \"1\",\n    \"result_list\": [\n      {\n        \"item_content_id\": \"A00000000Y1\",\n        \"item_execution_result\": \"{\\\"productId\\\":33030372006,\\\"success\\\":true}\"\n      }\n    ],\n    \"total_item_count\": \"1\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"job_id\": \"200000000060054475\",\n  \"success_item_count\": \"1\",\n  \"result_list\": [\n    {\n      \"item_content_id\": \"A00000000Y1\",\n      \"item_execution_result\": \"{\\\"productId\\\":33030372006,\\\"success\\\":true}\"\n    }\n  ],\n  \"total_item_count\": \"1\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
}
```


## Raw API Detail JSON

```json
{
  "metadata": {},
  "data": {
    "score": "",
    "sdkDownloadsLink": "https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip",
    "suggestionList": [],
    "id": 766,
    "lastModified": "2022-04-12 10:40:12",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1791,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 766,
        "errorCodes": {
          "data": [],
          "id": null
        },
        "commonParameters": {
          "data": [
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "app_key",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "Unique app ID issued by AE Open Platform console when you apply for an app category"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "timestamp",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "access_token",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "API interface call credentials"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "sign_method",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "The HMAC hash algorithm you are using to calculate your signature"
            },
            {
              "treeId": null,
              "data": [],
              "children": [],
              "name": "sign",
              "id": null,
              "type": "String",
              "required": true,
              "desc": "Part of the authentication process that is used for identifying and verifying who is sending a request (click <a target='_blank' href='https://developers.aliexpress.com/doc.htm?docId=107468&docType=1'>here</a> for details)"
            }
          ],
          "id": 672
        },
        "title": "aliexpress.solution.feed.query",
        "path": "aliexpress.solution.feed.query",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "job_id",
                  "demo": "200000000060054475",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "result->job_id",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 2612410,
                  "apiId": "209013",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "jobId",
                  "parentId": 2612408,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"job id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "success_item_count",
                  "demo": "1",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "result->success_item_count",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 2612411,
                  "apiId": "209013",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "successItemNum",
                  "parentId": 2612408,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Count of successful items after executed under this job\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "3",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result_list",
                  "demo": "",
                  "required": false,
                  "paramType": "9",
                  "mappingValue": "result->result_list",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "item_execution_result",
                      "demo": "{\"productId\":33030372006,\"success\":true}",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->item_execution_result",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 2612416,
                      "apiId": "209013",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "content",
                      "parentId": 2612415,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Execution result of each item\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "item_content_id",
                      "demo": "A00000000Y1",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->item_content_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 2612417,
                      "apiId": "209013",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "itemContentId",
                      "parentId": 2612415,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Corresponding to the item_content_id defined by the seller when invoking the API: aliexpress.solution.feed.submit\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 2612415,
                  "apiId": "209013",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "itemExecuteResultList",
                  "parentId": 2612408,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.List<com.aliexpress.spain.feed.dto.response.SingleItemResponseDTO>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Result list after all the item_content,which were previously submitted through API:aliexpress.solution.feed.submit, have been executed , including both successful and unsuccessful items.\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "total_item_count",
                  "demo": "1",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "result->total_item_count",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 2612418,
                  "apiId": "209013",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "totalItemNum",
                  "parentId": 2612408,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Count of total items under this job\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "job_id",
                  "demo": "200000000060054475",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 2612403,
                  "apiId": "209013",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "jobId",
                  "parentId": 2612402,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"job id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.solution.feed.query\");\nrequest.addApiParameter(\"job_id\", \"200000000060054475\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.solution.feed.query');\n$request->addApiParam('job_id','200000000060054475');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.solution.feed.query\");\nrequest.AddApiParameter(\"job_id\", \"200000000060054475\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.solution.feed.query')\nrequest.add_api_parameter(\"job_id\", \"200000000060054475\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.solution.feed.query')\nrequest.add_api_param('job_id', '200000000060054475')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.solution.feed.query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814594644' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'job_id=200000000060054475' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 671,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_solution_feed_query_response\": {\n    \"job_id\": \"200000000060054475\",\n    \"success_item_count\": \"1\",\n    \"result_list\": [\n      {\n        \"item_content_id\": \"A00000000Y1\",\n        \"item_execution_result\": \"{\\\"productId\\\":33030372006,\\\"success\\\":true}\"\n      }\n    ],\n    \"total_item_count\": \"1\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"job_id\": \"200000000060054475\",\n  \"success_item_count\": \"1\",\n  \"result_list\": [\n    {\n      \"item_content_id\": \"A00000000Y1\",\n      \"item_execution_result\": \"{\\\"productId\\\":33030372006,\\\"success\\\":true}\"\n    }\n  ],\n  \"total_item_count\": \"1\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 671
        },
        "endpointParams": {
          "data": [],
          "id": 672
        },
        "lastModified": "2022-04-12 10:40:12",
        "parameters": {
          "data": [
            {
              "treeId": 2612403,
              "data": [],
              "children": [],
              "name": "job_id",
              "id": 672,
              "type": "Number",
              "required": false,
              "desc": "job id"
            }
          ],
          "id": 672
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1791,
        "desc": "API for query the execution result of feed.",
        "outputParameters": {
          "data": [
            {
              "treeId": 2612410,
              "data": [],
              "children": [],
              "name": "job_id",
              "id": 674,
              "type": "Number",
              "required": false,
              "desc": "job id"
            },
            {
              "treeId": 2612411,
              "data": [],
              "children": [],
              "name": "success_item_count",
              "id": 674,
              "type": "Number",
              "required": false,
              "desc": "Count of successful items after executed under this job"
            },
            {
              "treeId": 2612415,
              "data": [],
              "children": [
                {
                  "treeId": 2612416,
                  "data": [],
                  "children": [],
                  "name": "item_execution_result",
                  "id": 674,
                  "type": "String",
                  "required": false,
                  "desc": "Execution result of each item"
                },
                {
                  "treeId": 2612417,
                  "data": [],
                  "children": [],
                  "name": "item_content_id",
                  "id": 674,
                  "type": "String",
                  "required": false,
                  "desc": "Corresponding to the item_content_id defined by the seller when invoking the API: aliexpress.solution.feed.submit"
                }
              ],
              "name": "result_list",
              "id": 674,
              "type": "Object[]",
              "required": false,
              "desc": "Result list after all the item_content,which were previously submitted through API:aliexpress.solution.feed.submit, have been executed , including both successful and unsuccessful items."
            },
            {
              "treeId": 2612418,
              "data": [],
              "children": [],
              "name": "total_item_count",
              "id": 674,
              "type": "Number",
              "required": false,
              "desc": "Count of total items under this job"
            }
          ],
          "id": 674
        }
      }
    ]
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```

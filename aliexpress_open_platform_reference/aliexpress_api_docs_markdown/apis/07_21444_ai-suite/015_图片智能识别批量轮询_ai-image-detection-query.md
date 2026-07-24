# 图片智能识别批量轮询

- Category: AI Suite (21444)
- Path: `/ai/image/detection/query`
- Method: `GET/POST`
- Doc ID: `1554`
- Latest update: 2024-01-15 11:23:11
- View count at download: 760
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21444&path=%2Fai%2Fimage%2Fdetection%2Fquery&methodType=GET%2FPOST

## Description

帮助万级商品，自动识别与分流。智能筛选出，带有：文字、色块、特殊名称、半透明元素等的图片。


## Endpoint Parameters

_None documented._


## Common Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| app_key | String | Yes | Unique app ID issued by AE Open Platform console when you apply for an app category |
| timestamp | String | Yes | The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time |
| access_token | String | No | API interface call credentials |
| sign_method | String | Yes | The HMAC hash algorithm you are using to calculate your signature |
| sign | String | Yes | Part of the authentication process that is used for identifying and verifying who is sending a request (click here (https://developers.aliexpress.com/doc.htm?docId=107468&docType=1) for details) |


## Request Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| taskId | String | Yes | 提交接口生成的taskId |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| resCode | Number | Yes | 返回码，200为成功 |
| data | Object | Yes | 返回结果JSON，返回结果Listof每张图： 每张URL的BizID（为：回传后判断顺序） 主体水印：有/无； Product：Semi-Transparent Elements; 背景水印：有/无； Background：Semi-Transparent Elements; 主体文字：有/无； Product：Characters; 背景文字：有/无； Background：Characters; 主体Logo：有/无； Product：Specific Names; 背景Logo：有/无； Background：Specific Names; 主体含字色块：有/无； Product：Color-blocks with characters 背景含字色块：有/无； Background：Color-blocks with characters |
| requestId | String | Yes | 请求唯一ID |
| success | Boolean | Yes | 是否成功 |
| resMessage | String | Yes | 返回message |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 501 | rate limit exceed | 当前接口达到限流，请联系我们调整限流值。 The interface has reached its rate limit. Please contact us to adjust the rate limit settings. |
| 700 | invalid input 代表入参中有格式不符合要求， resMessage会返回详细的不符合要求的字段 会透出具体什么字段没有填好 | 入参中存在不符合要求的输入； resMessage会返回详细的不符合要求的字段信息。 |
| 801 | model failed | 系统调用异常，可再重试调用。 |
| 900 | tpp url error | 系统调用异常，可再重试调用。 |
| 1000 | content has sensitive data, please try other input | 入参中存在未通过安全风控检测的内容，请更换输入内容再尝试。 |
| 1001 | content control failed, please retry | 风控检测调用异常，可再重试调用。 |
| 1002 | content risk filter failed, please contact us | 系统调用异常，请联系我们排查。 |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "/ai/image/detection/query_response": {
 "data": {
 "usage": 0,
 "taskResult": [
 {
 "usage": 1,
 "taskResult": {
 "backgroundColorBlocksWithCharacter": true,
 "productSemitransparentElement": false,
 "backgroundSpecificName": false,
 "backgroundSemitransparentElement": false,
 "productColorBlocksWithCharacter": false,
 "productCharacter": false,
 "backgroundCharacter": true,
 "productSpecificName": false
 },
 "class": "com.aidc.service.api.client.image.dto.ImageDetectResultResponse",
 "taskStatus": "finished"
 }
 ],
 "taskStatus": "finished",
 "taskId": "aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61"
 },
 "requestId": "212cdf3216977940947813371ef28c",
 "success": "true",
 "resCode": "200",
 "resMessage": "invalid input"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "data": {
 "usage": 0,
 "taskResult": [
 {
 "usage": 1,
 "taskResult": {
 "backgroundColorBlocksWithCharacter": true,
 "productSemitransparentElement": false,
 "backgroundSpecificName": false,
 "backgroundSemitransparentElement": false,
 "productColorBlocksWithCharacter": false,
 "productCharacter": false,
 "backgroundCharacter": true,
 "productSpecificName": false
 },
 "class": "com.aidc.service.api.client.image.dto.ImageDetectResultResponse",
 "taskStatus": "finished"
 }
 ],
 "taskStatus": "finished",
 "taskId": "aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61"
 },
 "requestId": "212cdf3216977940947813371ef28c",
 "success": "true",
 "resCode": "200",
 "resMessage": "invalid input",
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
      "paramName": "resCode",
      "demo": "200",
      "required": true,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4072478,
      "apiId": "301590",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 4072477,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回码，200为成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "data",
      "demo": "{   \"taskMessage\": null,   \"usage\": 0,   \"taskResult\": [     {       \"taskMessage\": null,       \"usage\": 1,       \"taskResult\": {         \"backgroundColorBlocksWithCharacter\": true,         \"productSemitransparentElement\": false,         \"backgroundSpecificName\": false,         \"usage\": null,         \"backgroundSemitransparentElement\": false,         \"productColorBlocksWithCharacter\": false,         \"productCharacter\": false,         \"backgroundCharacter\": true,         \"productSpecificName\": false       },       \"taskErrorCode\": null,       \"class\": \"com.aidc.service.api.client.image.dto.ImageDetectResultResponse\",       \"taskStatus\": \"finished\",       \"taskId\": null,       \"requestBizId\": null     }   ],   \"taskErrorCode\": null,   \"taskStatus\": \"finished\",   \"taskId\": \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\",   \"requestBizId\": null }",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4072479,
      "apiId": "301590",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 4072477,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Object",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回结果JSON，返回结果Listof每张图： 每张URL的BizID（为：回传后判断顺序） 主体水印：有/无； Product：Semi-Transparent Elements;  背景水印：有/无； Background：Semi-Transparent Elements;  主体文字：有/无； Product：Characters;  背景文字：有/无； Background：Characters;  主体Logo：有/无； Product：Specific Names;  背景Logo：有/无； Background：Specific Names;  主体含字色块：有/无； Product：Color-blocks with characters 背景含字色块：有/无； Background：Color-blocks with characters\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "requestId",
      "demo": "212cdf3216977940947813371ef28c",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4072480,
      "apiId": "301590",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "requestId",
      "parentId": 4072477,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求唯一ID\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "success",
      "demo": "true",
      "required": true,
      "paramType": "3",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4072481,
      "apiId": "301590",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4072477,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resMessage",
      "demo": "invalid input",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4072482,
      "apiId": "301590",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "message",
      "parentId": 4072477,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回message\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "taskId",
      "demo": "aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4072475,
      "apiId": "301590",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "taskId",
      "parentId": 4072474,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"提交接口生成的taskId\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/detection/query\");\nrequest.addApiParameter(\"taskId\", \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/detection/query');\n$request->addApiParam('taskId','aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/detection/query\");\nrequest.AddApiParameter(\"taskId\", \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/detection/query')\nrequest.add_api_parameter(\"taskId\", \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/detection/query')\nrequest.add_api_param('taskId', 'aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/ai/image/detection/query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814127040' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'taskId=aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2162,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/detection/query_response\": {\n    \"data\": {\n      \"usage\": 0,\n      \"taskResult\": [\n        {\n          \"usage\": 1,\n          \"taskResult\": {\n            \"backgroundColorBlocksWithCharacter\": true,\n            \"productSemitransparentElement\": false,\n            \"backgroundSpecificName\": false,\n            \"backgroundSemitransparentElement\": false,\n            \"productColorBlocksWithCharacter\": false,\n            \"productCharacter\": false,\n            \"backgroundCharacter\": true,\n            \"productSpecificName\": false\n          },\n          \"class\": \"com.aidc.service.api.client.image.dto.ImageDetectResultResponse\",\n          \"taskStatus\": \"finished\"\n        }\n      ],\n      \"taskStatus\": \"finished\",\n      \"taskId\": \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\"\n    },\n    \"requestId\": \"212cdf3216977940947813371ef28c\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"invalid input\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"usage\": 0,\n    \"taskResult\": [\n      {\n        \"usage\": 1,\n        \"taskResult\": {\n          \"backgroundColorBlocksWithCharacter\": true,\n          \"productSemitransparentElement\": false,\n          \"backgroundSpecificName\": false,\n          \"backgroundSemitransparentElement\": false,\n          \"productColorBlocksWithCharacter\": false,\n          \"productCharacter\": false,\n          \"backgroundCharacter\": true,\n          \"productSpecificName\": false\n        },\n        \"class\": \"com.aidc.service.api.client.image.dto.ImageDetectResultResponse\",\n        \"taskStatus\": \"finished\"\n      }\n    ],\n    \"taskStatus\": \"finished\",\n    \"taskId\": \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\"\n  },\n  \"requestId\": \"212cdf3216977940947813371ef28c\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"invalid input\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1554,
    "lastModified": "2024-01-15 11:23:11",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 760,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1554,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "rate limit exceed",
              "code": "501",
              "data": [],
              "solution": "当前接口达到限流，请联系我们调整限流值。\tThe interface has reached its rate limit. Please contact us to adjust the rate limit settings.",
              "id": 2164
            },
            {
              "codeDesc": "invalid input\t代表入参中有格式不符合要求， resMessage会返回详细的不符合要求的字段 会透出具体什么字段没有填好",
              "code": "700",
              "data": [],
              "solution": "入参中存在不符合要求的输入； resMessage会返回详细的不符合要求的字段信息。",
              "id": 2164
            },
            {
              "codeDesc": "model failed",
              "code": "801",
              "data": [],
              "solution": "系统调用异常，可再重试调用。",
              "id": 2164
            },
            {
              "codeDesc": "tpp url error",
              "code": "900",
              "data": [],
              "solution": "系统调用异常，可再重试调用。",
              "id": 2164
            },
            {
              "codeDesc": "content has sensitive data, please try other input",
              "code": "1000",
              "data": [],
              "solution": "入参中存在未通过安全风控检测的内容，请更换输入内容再尝试。",
              "id": 2164
            },
            {
              "codeDesc": "content control failed, please retry",
              "code": "1001",
              "data": [],
              "solution": "风控检测调用异常，可再重试调用。",
              "id": 2164
            },
            {
              "codeDesc": "content risk filter failed, please contact us",
              "code": "1002",
              "data": [],
              "solution": "系统调用异常，请联系我们排查。",
              "id": 2164
            }
          ],
          "id": 2164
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
              "required": false,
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
          "id": 2163
        },
        "title": "图片智能识别批量轮询",
        "path": "/ai/image/detection/query",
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
                  "paramName": "resCode",
                  "demo": "200",
                  "required": true,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4072478,
                  "apiId": "301590",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 4072477,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回码，200为成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "data",
                  "demo": "{   \"taskMessage\": null,   \"usage\": 0,   \"taskResult\": [     {       \"taskMessage\": null,       \"usage\": 1,       \"taskResult\": {         \"backgroundColorBlocksWithCharacter\": true,         \"productSemitransparentElement\": false,         \"backgroundSpecificName\": false,         \"usage\": null,         \"backgroundSemitransparentElement\": false,         \"productColorBlocksWithCharacter\": false,         \"productCharacter\": false,         \"backgroundCharacter\": true,         \"productSpecificName\": false       },       \"taskErrorCode\": null,       \"class\": \"com.aidc.service.api.client.image.dto.ImageDetectResultResponse\",       \"taskStatus\": \"finished\",       \"taskId\": null,       \"requestBizId\": null     }   ],   \"taskErrorCode\": null,   \"taskStatus\": \"finished\",   \"taskId\": \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\",   \"requestBizId\": null }",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4072479,
                  "apiId": "301590",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 4072477,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Object",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回结果JSON，返回结果Listof每张图： 每张URL的BizID（为：回传后判断顺序） 主体水印：有/无； Product：Semi-Transparent Elements;  背景水印：有/无； Background：Semi-Transparent Elements;  主体文字：有/无； Product：Characters;  背景文字：有/无； Background：Characters;  主体Logo：有/无； Product：Specific Names;  背景Logo：有/无； Background：Specific Names;  主体含字色块：有/无； Product：Color-blocks with characters 背景含字色块：有/无； Background：Color-blocks with characters\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "requestId",
                  "demo": "212cdf3216977940947813371ef28c",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4072480,
                  "apiId": "301590",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "requestId",
                  "parentId": 4072477,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求唯一ID\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "success",
                  "demo": "true",
                  "required": true,
                  "paramType": "3",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4072481,
                  "apiId": "301590",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4072477,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resMessage",
                  "demo": "invalid input",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4072482,
                  "apiId": "301590",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "message",
                  "parentId": 4072477,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回message\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "taskId",
                  "demo": "aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4072475,
                  "apiId": "301590",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "taskId",
                  "parentId": 4072474,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"提交接口生成的taskId\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/detection/query\");\nrequest.addApiParameter(\"taskId\", \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/detection/query');\n$request->addApiParam('taskId','aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/detection/query\");\nrequest.AddApiParameter(\"taskId\", \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/detection/query')\nrequest.add_api_parameter(\"taskId\", \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/detection/query')\nrequest.add_api_param('taskId', 'aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/ai/image/detection/query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814127040' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'taskId=aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2162,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/detection/query_response\": {\n    \"data\": {\n      \"usage\": 0,\n      \"taskResult\": [\n        {\n          \"usage\": 1,\n          \"taskResult\": {\n            \"backgroundColorBlocksWithCharacter\": true,\n            \"productSemitransparentElement\": false,\n            \"backgroundSpecificName\": false,\n            \"backgroundSemitransparentElement\": false,\n            \"productColorBlocksWithCharacter\": false,\n            \"productCharacter\": false,\n            \"backgroundCharacter\": true,\n            \"productSpecificName\": false\n          },\n          \"class\": \"com.aidc.service.api.client.image.dto.ImageDetectResultResponse\",\n          \"taskStatus\": \"finished\"\n        }\n      ],\n      \"taskStatus\": \"finished\",\n      \"taskId\": \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\"\n    },\n    \"requestId\": \"212cdf3216977940947813371ef28c\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"invalid input\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"usage\": 0,\n    \"taskResult\": [\n      {\n        \"usage\": 1,\n        \"taskResult\": {\n          \"backgroundColorBlocksWithCharacter\": true,\n          \"productSemitransparentElement\": false,\n          \"backgroundSpecificName\": false,\n          \"backgroundSemitransparentElement\": false,\n          \"productColorBlocksWithCharacter\": false,\n          \"productCharacter\": false,\n          \"backgroundCharacter\": true,\n          \"productSpecificName\": false\n        },\n        \"class\": \"com.aidc.service.api.client.image.dto.ImageDetectResultResponse\",\n        \"taskStatus\": \"finished\"\n      }\n    ],\n    \"taskStatus\": \"finished\",\n    \"taskId\": \"aaec3c88-3968-42c1-8ed0-b0e9ccf1ed61\"\n  },\n  \"requestId\": \"212cdf3216977940947813371ef28c\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"invalid input\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2162
        },
        "endpointParams": {
          "data": [],
          "id": 2163
        },
        "lastModified": "2024-01-15 11:23:11",
        "parameters": {
          "data": [
            {
              "treeId": 4072475,
              "data": [],
              "children": [],
              "name": "taskId",
              "id": 2163,
              "type": "String",
              "required": true,
              "desc": "提交接口生成的taskId"
            }
          ],
          "id": 2163
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 760,
        "desc": "帮助万级商品，自动识别与分流。智能筛选出，带有：文字、色块、特殊名称、半透明元素等的图片。",
        "outputParameters": {
          "data": [
            {
              "treeId": 4072478,
              "data": [],
              "children": [],
              "name": "resCode",
              "id": 2165,
              "type": "Number",
              "required": true,
              "desc": "返回码，200为成功"
            },
            {
              "treeId": 4072479,
              "data": [],
              "children": [],
              "name": "data",
              "id": 2165,
              "type": "Object",
              "required": true,
              "desc": "返回结果JSON，返回结果Listof每张图： 每张URL的BizID（为：回传后判断顺序） 主体水印：有/无； Product：Semi-Transparent Elements;  背景水印：有/无； Background：Semi-Transparent Elements;  主体文字：有/无； Product：Characters;  背景文字：有/无； Background：Characters;  主体Logo：有/无； Product：Specific Names;  背景Logo：有/无； Background：Specific Names;  主体含字色块：有/无； Product：Color-blocks with characters 背景含字色块：有/无； Background：Color-blocks with characters"
            },
            {
              "treeId": 4072480,
              "data": [],
              "children": [],
              "name": "requestId",
              "id": 2165,
              "type": "String",
              "required": true,
              "desc": "请求唯一ID"
            },
            {
              "treeId": 4072481,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2165,
              "type": "Boolean",
              "required": true,
              "desc": "是否成功"
            },
            {
              "treeId": 4072482,
              "data": [],
              "children": [],
              "name": "resMessage",
              "id": 2165,
              "type": "String",
              "required": true,
              "desc": "返回message"
            }
          ],
          "id": 2165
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

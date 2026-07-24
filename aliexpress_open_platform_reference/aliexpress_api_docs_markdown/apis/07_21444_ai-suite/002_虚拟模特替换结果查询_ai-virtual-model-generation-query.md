# 虚拟模特替换结果查询

- Category: AI Suite (21444)
- Path: `/ai/virtual/model/generation/query`
- Method: `GET/POST`
- Doc ID: `1453`
- Latest update: 2023-11-21 15:41:09
- View count at download: 972
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21444&path=%2Fai%2Fvirtual%2Fmodel%2Fgeneration%2Fquery&methodType=GET%2FPOST

## Description

获取批量模特商品图片结果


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
| taskId | String | Yes | 任务执行ID |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| resCode | Number | Yes | 服务code参数，200为成功 |
| data | Object | Yes | 结果json数据 |
| &nbsp;&nbsp;&nbsp;taskMessage | String | Yes | 任务返回信息 |
| &nbsp;&nbsp;&nbsp;taskResult | Object[] | Yes | 任务执行结果 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;width | Number | Yes | 生成图片宽度 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;url | String | Yes | 生成图片URL |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;height | Number | Yes | 生成图片高度 |
| &nbsp;&nbsp;&nbsp;taskId | String | Yes | 任务执行ID |
| &nbsp;&nbsp;&nbsp;taskStatus | String | Yes | 任务执行状态 |
| requestId | String | Yes | 唯一标志用来排查问题 |
| success | Boolean | Yes | 是否成功 |
| resMessage | String | Yes | 请求message |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 501 | rate limit exceed | 代表当前接口到达限流，请联系我们调大限流值 |
| 1000 | The content contains sensitive information, please try again! | 代表当前接口入参有不符合风控策略的内容。请尝试换一下输入内容 |
| 1001 | risk control service has occur error，please try again! | 风控校验异常，请重试 |
| 1002 | unknown risk control style, please try again! | 风控异常，请联系我们排查 |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "/ai/virtual/model/generation/query_response": {
 "data": {
 "taskMessage": "null",
 "taskResult": [
 {
 "width": "768",
 "url": "生成图片URL",
 "height": "1016"
 }
 ],
 "taskId": "exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d",
 "taskStatus": "finished"
 },
 "requestId": "217904381ed67d",
 "success": "true",
 "resCode": "200",
 "resMessage": "success"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "data": {
 "taskMessage": "null",
 "taskResult": [
 {
 "width": "768",
 "url": "生成图片URL",
 "height": "1016"
 }
 ],
 "taskId": "exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d",
 "taskStatus": "finished"
 },
 "requestId": "217904381ed67d",
 "success": "true",
 "resCode": "200",
 "resMessage": "success",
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
      "id": 4077157,
      "apiId": "301710",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 4077156,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"服务code参数，200为成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "data",
      "demo": "结果json数据",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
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
          "paramName": "taskMessage",
          "demo": "null",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4077159,
          "apiId": "301710",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "taskMessage",
          "parentId": 4077158,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"任务返回信息\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "taskResult",
          "demo": "任务执行结果",
          "required": true,
          "paramType": "9",
          "mappingValue": "",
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
              "paramName": "width",
              "demo": "768",
              "required": true,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4077161,
              "apiId": "301710",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "width",
              "parentId": 4077160,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.Integer",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"生成图片宽度\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "url",
              "demo": "生成图片URL",
              "required": true,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4077162,
              "apiId": "301710",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "url",
              "parentId": 4077160,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"生成图片URL\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "height",
              "demo": "1016",
              "required": true,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4077163,
              "apiId": "301710",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "height",
              "parentId": 4077160,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.Integer",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"生成图片高度\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4077160,
          "apiId": "301710",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "taskResult",
          "parentId": 4077158,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.util.List<com.aidc.service.api.client.image.dto.ImageGenClothesResponse>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"任务执行结果\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "taskId",
          "demo": "exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4077164,
          "apiId": "301710",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "taskId",
          "parentId": 4077158,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"任务执行ID\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "taskStatus",
          "demo": "finished",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4077165,
          "apiId": "301710",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "taskStatus",
          "parentId": 4077158,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"任务执行状态\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4077158,
      "apiId": "301710",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 4077156,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.aidc.service.api.client.image.dto.VirtualModelGenerationGetResponse",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"结果json数据\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "requestId",
      "demo": "217904381ed67d",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4077166,
      "apiId": "301710",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "requestId",
      "parentId": 4077156,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"唯一标志用来排查问题\"}]"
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
      "id": 4077167,
      "apiId": "301710",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4077156,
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
      "demo": "success",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4077168,
      "apiId": "301710",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "message",
      "parentId": 4077156,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求message\"}]"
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
      "demo": "任务ID",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4077154,
      "apiId": "301710",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "taskId",
      "parentId": 4077153,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"任务执行ID\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/virtual/model/generation/query\");\nrequest.addApiParameter(\"taskId\", \"\\u4EFB\\u52A1ID\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/virtual/model/generation/query');\n$request->addApiParam('taskId','\\u4EFB\\u52A1ID');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/virtual/model/generation/query\");\nrequest.AddApiParameter(\"taskId\", \"\\u4EFB\\u52A1ID\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/virtual/model/generation/query')\nrequest.add_api_parameter(\"taskId\", \"\\u4EFB\\u52A1ID\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/virtual/model/generation/query')\nrequest.add_api_param('taskId', '\\u4EFB\\u52A1ID')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/ai/virtual/model/generation/query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814111065' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'taskId=%E4%BB%BB%E5%8A%A1ID' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2040,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/virtual/model/generation/query_response\": {\n    \"data\": {\n      \"taskMessage\": \"null\",\n      \"taskResult\": [\n        {\n          \"width\": \"768\",\n          \"url\": \"生成图片URL\",\n          \"height\": \"1016\"\n        }\n      ],\n      \"taskId\": \"exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d\",\n      \"taskStatus\": \"finished\"\n    },\n    \"requestId\": \"217904381ed67d\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"taskMessage\": \"null\",\n    \"taskResult\": [\n      {\n        \"width\": \"768\",\n        \"url\": \"生成图片URL\",\n        \"height\": \"1016\"\n      }\n    ],\n    \"taskId\": \"exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d\",\n    \"taskStatus\": \"finished\"\n  },\n  \"requestId\": \"217904381ed67d\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1453,
    "lastModified": "2023-11-21 15:41:09",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 972,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1453,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "rate limit exceed",
              "code": "501",
              "data": [],
              "solution": "代表当前接口到达限流，请联系我们调大限流值",
              "id": 2042
            },
            {
              "codeDesc": "The content contains sensitive information, please try again!",
              "code": "1000",
              "data": [],
              "solution": "代表当前接口入参有不符合风控策略的内容。请尝试换一下输入内容",
              "id": 2042
            },
            {
              "codeDesc": "risk control service has occur error，please try again!",
              "code": "1001",
              "data": [],
              "solution": "风控校验异常，请重试",
              "id": 2042
            },
            {
              "codeDesc": "unknown risk control style, please try again!",
              "code": "1002",
              "data": [],
              "solution": "风控异常，请联系我们排查",
              "id": 2042
            }
          ],
          "id": 2042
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
          "id": 2041
        },
        "title": " 虚拟模特替换结果查询",
        "path": "/ai/virtual/model/generation/query",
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
                  "id": 4077157,
                  "apiId": "301710",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 4077156,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"服务code参数，200为成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "data",
                  "demo": "结果json数据",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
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
                      "paramName": "taskMessage",
                      "demo": "null",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4077159,
                      "apiId": "301710",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "taskMessage",
                      "parentId": 4077158,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"任务返回信息\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "taskResult",
                      "demo": "任务执行结果",
                      "required": true,
                      "paramType": "9",
                      "mappingValue": "",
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
                          "paramName": "width",
                          "demo": "768",
                          "required": true,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4077161,
                          "apiId": "301710",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "width",
                          "parentId": 4077160,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.Integer",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"生成图片宽度\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "url",
                          "demo": "生成图片URL",
                          "required": true,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4077162,
                          "apiId": "301710",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "url",
                          "parentId": 4077160,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"生成图片URL\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "height",
                          "demo": "1016",
                          "required": true,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4077163,
                          "apiId": "301710",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "height",
                          "parentId": 4077160,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.Integer",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"生成图片高度\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4077160,
                      "apiId": "301710",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "taskResult",
                      "parentId": 4077158,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.util.List<com.aidc.service.api.client.image.dto.ImageGenClothesResponse>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"任务执行结果\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "taskId",
                      "demo": "exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4077164,
                      "apiId": "301710",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "taskId",
                      "parentId": 4077158,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"任务执行ID\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "taskStatus",
                      "demo": "finished",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4077165,
                      "apiId": "301710",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "taskStatus",
                      "parentId": 4077158,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"任务执行状态\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4077158,
                  "apiId": "301710",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 4077156,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.aidc.service.api.client.image.dto.VirtualModelGenerationGetResponse",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"结果json数据\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "requestId",
                  "demo": "217904381ed67d",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4077166,
                  "apiId": "301710",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "requestId",
                  "parentId": 4077156,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"唯一标志用来排查问题\"}]"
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
                  "id": 4077167,
                  "apiId": "301710",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4077156,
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
                  "demo": "success",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4077168,
                  "apiId": "301710",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "message",
                  "parentId": 4077156,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求message\"}]"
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
                  "demo": "任务ID",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4077154,
                  "apiId": "301710",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "taskId",
                  "parentId": 4077153,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"任务执行ID\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/virtual/model/generation/query\");\nrequest.addApiParameter(\"taskId\", \"\\u4EFB\\u52A1ID\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/virtual/model/generation/query');\n$request->addApiParam('taskId','\\u4EFB\\u52A1ID');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/virtual/model/generation/query\");\nrequest.AddApiParameter(\"taskId\", \"\\u4EFB\\u52A1ID\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/virtual/model/generation/query')\nrequest.add_api_parameter(\"taskId\", \"\\u4EFB\\u52A1ID\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/virtual/model/generation/query')\nrequest.add_api_param('taskId', '\\u4EFB\\u52A1ID')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/ai/virtual/model/generation/query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814111065' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'taskId=%E4%BB%BB%E5%8A%A1ID' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2040,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/virtual/model/generation/query_response\": {\n    \"data\": {\n      \"taskMessage\": \"null\",\n      \"taskResult\": [\n        {\n          \"width\": \"768\",\n          \"url\": \"生成图片URL\",\n          \"height\": \"1016\"\n        }\n      ],\n      \"taskId\": \"exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d\",\n      \"taskStatus\": \"finished\"\n    },\n    \"requestId\": \"217904381ed67d\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"taskMessage\": \"null\",\n    \"taskResult\": [\n      {\n        \"width\": \"768\",\n        \"url\": \"生成图片URL\",\n        \"height\": \"1016\"\n      }\n    ],\n    \"taskId\": \"exxxxx0b-fefxxxxf-4xxx0-8fb-0xxxx72d\",\n    \"taskStatus\": \"finished\"\n  },\n  \"requestId\": \"217904381ed67d\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2040
        },
        "endpointParams": {
          "data": [],
          "id": 2041
        },
        "lastModified": "2023-11-21 15:41:09",
        "parameters": {
          "data": [
            {
              "treeId": 4077154,
              "data": [],
              "children": [],
              "name": "taskId",
              "id": 2041,
              "type": "String",
              "required": true,
              "desc": "任务执行ID"
            }
          ],
          "id": 2041
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 972,
        "desc": "获取批量模特商品图片结果",
        "outputParameters": {
          "data": [
            {
              "treeId": 4077157,
              "data": [],
              "children": [],
              "name": "resCode",
              "id": 2043,
              "type": "Number",
              "required": true,
              "desc": "服务code参数，200为成功"
            },
            {
              "treeId": 4077158,
              "data": [],
              "children": [
                {
                  "treeId": 4077159,
                  "data": [],
                  "children": [],
                  "name": "taskMessage",
                  "id": 2043,
                  "type": "String",
                  "required": true,
                  "desc": "任务返回信息"
                },
                {
                  "treeId": 4077160,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4077161,
                      "data": [],
                      "children": [],
                      "name": "width",
                      "id": 2043,
                      "type": "Number",
                      "required": true,
                      "desc": "生成图片宽度"
                    },
                    {
                      "treeId": 4077162,
                      "data": [],
                      "children": [],
                      "name": "url",
                      "id": 2043,
                      "type": "String",
                      "required": true,
                      "desc": "生成图片URL"
                    },
                    {
                      "treeId": 4077163,
                      "data": [],
                      "children": [],
                      "name": "height",
                      "id": 2043,
                      "type": "Number",
                      "required": true,
                      "desc": "生成图片高度"
                    }
                  ],
                  "name": "taskResult",
                  "id": 2043,
                  "type": "Object[]",
                  "required": true,
                  "desc": "任务执行结果"
                },
                {
                  "treeId": 4077164,
                  "data": [],
                  "children": [],
                  "name": "taskId",
                  "id": 2043,
                  "type": "String",
                  "required": true,
                  "desc": "任务执行ID"
                },
                {
                  "treeId": 4077165,
                  "data": [],
                  "children": [],
                  "name": "taskStatus",
                  "id": 2043,
                  "type": "String",
                  "required": true,
                  "desc": "任务执行状态"
                }
              ],
              "name": "data",
              "id": 2043,
              "type": "Object",
              "required": true,
              "desc": "结果json数据"
            },
            {
              "treeId": 4077166,
              "data": [],
              "children": [],
              "name": "requestId",
              "id": 2043,
              "type": "String",
              "required": true,
              "desc": "唯一标志用来排查问题"
            },
            {
              "treeId": 4077167,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2043,
              "type": "Boolean",
              "required": true,
              "desc": "是否成功"
            },
            {
              "treeId": 4077168,
              "data": [],
              "children": [],
              "name": "resMessage",
              "id": 2043,
              "type": "String",
              "required": true,
              "desc": "请求message"
            }
          ],
          "id": 2043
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

# Platform logistics ready to ship

- Category: AliExpress Direct Logistic (21458)
- Path: `aliexpress.asf.local.supply.platform.logistics.rts`
- Method: `GET/POST`
- Doc ID: `1971`
- Latest update: 2025-09-16 02:54:43
- View count at download: 1368
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21458&path=aliexpress.asf.local.supply.platform.logistics.rts&methodType=GET%2FPOST

## Description

You can use this interface to ship packages that have already been packed for platform logistics orders. After this operation, logistics will come to collect the packages. Please note that this interface should not be used for DBS packages.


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
| tradeOrderId | Number | Yes | tradeOrderId |
| locale | String | Yes | locale |
| trackingNumber | String | No | trackingNumber |
| packageId | String | No | packageId |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | result |
| &nbsp;&nbsp;&nbsp;data | Object | No | data |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;tradeOrderId | Number | No | tradeOrderId |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;trackingNumber | String | No | trackingNumber |
| &nbsp;&nbsp;&nbsp;success | Boolean | No | success |
| &nbsp;&nbsp;&nbsp;errorMessage | String | No | errorMessage |
| &nbsp;&nbsp;&nbsp;errorCode | String | No | errorCode |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_asf_local_supply_platform_logistics_rts_response": {
 "result": {
 "data": {
 "tradeOrderId": "tradeOrderId",
 "trackingNumber": "trackingNumber"
 },
 "success": " true",
 "errorMessage": "errorMessage",
 "errorCode": "errorCode"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "data": {
 "tradeOrderId": "tradeOrderId",
 "trackingNumber": "trackingNumber"
 },
 "success": " true",
 "errorMessage": "errorMessage",
 "errorCode": "errorCode"
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result",
      "demo": "result",
      "required": false,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "data",
          "required": false,
          "paramType": "4",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "tradeOrderId",
              "demo": "tradeOrderId",
              "required": false,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4184674,
              "apiId": "303814",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "tradeOrderId",
              "parentId": 4184673,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.Long",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"tradeOrderId\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "trackingNumber",
              "demo": "trackingNumber",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4184675,
              "apiId": "303814",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "trackingNumber",
              "parentId": 4184673,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"trackingNumber\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4184673,
          "apiId": "303814",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4184672,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "com.alibaba.ae.asf.openapi.v1.dto.response.PackResponse",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"data\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "success",
          "demo": " true",
          "required": false,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4184676,
          "apiId": "303814",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4184672,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\" success\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorMessage",
          "demo": "errorMessage",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4184677,
          "apiId": "303814",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4184672,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"errorMessage\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorCode",
          "demo": "errorCode",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4184678,
          "apiId": "303814",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4184672,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"errorCode\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4184672,
      "apiId": "303814",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "com.alibaba.ae.asf.openapi.v1.dto.OpenapiResponseDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "tradeOrderId",
      "demo": "tradeOrderId",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4184665,
      "apiId": "303814",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "tradeOrderId",
      "parentId": 4184664,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"tradeOrderId\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "locale",
      "demo": "es_ES",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4184666,
      "apiId": "303814",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "locale",
      "parentId": 4184664,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"locale\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "trackingNumber",
      "demo": "trackingNumber",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4184670,
      "apiId": "303814",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "mailNo",
      "parentId": 4184664,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"trackingNumber\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "packageId",
      "demo": "packageId",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4184671,
      "apiId": "303814",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "packageId",
      "parentId": 4184664,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"packageId\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.asf.local.supply.platform.logistics.rts\");\nrequest.addApiParameter(\"tradeOrderId\", \"tradeOrderId\");\nrequest.addApiParameter(\"locale\", \"es_ES\");\nrequest.addApiParameter(\"trackingNumber\", \"trackingNumber\");\nrequest.addApiParameter(\"packageId\", \"packageId\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.asf.local.supply.platform.logistics.rts');\n$request->addApiParam('tradeOrderId','tradeOrderId');\n$request->addApiParam('locale','es_ES');\n$request->addApiParam('trackingNumber','trackingNumber');\n$request->addApiParam('packageId','packageId');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.asf.local.supply.platform.logistics.rts\");\nrequest.AddApiParameter(\"tradeOrderId\", \"tradeOrderId\");\nrequest.AddApiParameter(\"locale\", \"es_ES\");\nrequest.AddApiParameter(\"trackingNumber\", \"trackingNumber\");\nrequest.AddApiParameter(\"packageId\", \"packageId\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.asf.local.supply.platform.logistics.rts')\nrequest.add_api_parameter(\"tradeOrderId\", \"tradeOrderId\")\nrequest.add_api_parameter(\"locale\", \"es_ES\")\nrequest.add_api_parameter(\"trackingNumber\", \"trackingNumber\")\nrequest.add_api_parameter(\"packageId\", \"packageId\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.asf.local.supply.platform.logistics.rts')\nrequest.add_api_param('tradeOrderId', 'tradeOrderId')\nrequest.add_api_param('locale', 'es_ES')\nrequest.add_api_param('trackingNumber', 'trackingNumber')\nrequest.add_api_param('packageId', 'packageId')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.asf.local.supply.platform.logistics.rts' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814540246' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tradeOrderId=tradeOrderId' \\\n-d 'locale=es_ES' \\\n-d 'trackingNumber=trackingNumber' \\\n-d 'packageId=packageId' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2858,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_asf_local_supply_platform_logistics_rts_response\": {\n    \"result\": {\n      \"data\": {\n        \"tradeOrderId\": \"tradeOrderId\",\n        \"trackingNumber\": \"trackingNumber\"\n      },\n      \"success\": \" true\",\n      \"errorMessage\": \"errorMessage\",\n      \"errorCode\": \"errorCode\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": {\n      \"tradeOrderId\": \"tradeOrderId\",\n      \"trackingNumber\": \"trackingNumber\"\n    },\n    \"success\": \" true\",\n    \"errorMessage\": \"errorMessage\",\n    \"errorCode\": \"errorCode\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1971,
    "lastModified": "2025-09-16 02:54:43",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1368,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1971,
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
          "id": 2859
        },
        "title": "Platform logistics ready to ship",
        "path": "aliexpress.asf.local.supply.platform.logistics.rts",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result",
                  "demo": "result",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "data",
                      "required": false,
                      "paramType": "4",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "tradeOrderId",
                          "demo": "tradeOrderId",
                          "required": false,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4184674,
                          "apiId": "303814",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "tradeOrderId",
                          "parentId": 4184673,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.Long",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"tradeOrderId\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "trackingNumber",
                          "demo": "trackingNumber",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4184675,
                          "apiId": "303814",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "trackingNumber",
                          "parentId": 4184673,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"trackingNumber\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4184673,
                      "apiId": "303814",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4184672,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "com.alibaba.ae.asf.openapi.v1.dto.response.PackResponse",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"data\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "success",
                      "demo": " true",
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4184676,
                      "apiId": "303814",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4184672,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\" success\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorMessage",
                      "demo": "errorMessage",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4184677,
                      "apiId": "303814",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4184672,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"errorMessage\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorCode",
                      "demo": "errorCode",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4184678,
                      "apiId": "303814",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4184672,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"errorCode\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4184672,
                  "apiId": "303814",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "com.alibaba.ae.asf.openapi.v1.dto.OpenapiResponseDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "tradeOrderId",
                  "demo": "tradeOrderId",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4184665,
                  "apiId": "303814",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "tradeOrderId",
                  "parentId": 4184664,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"tradeOrderId\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "locale",
                  "demo": "es_ES",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4184666,
                  "apiId": "303814",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "locale",
                  "parentId": 4184664,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"locale\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "trackingNumber",
                  "demo": "trackingNumber",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4184670,
                  "apiId": "303814",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "mailNo",
                  "parentId": 4184664,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"trackingNumber\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "packageId",
                  "demo": "packageId",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4184671,
                  "apiId": "303814",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "packageId",
                  "parentId": 4184664,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"packageId\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.asf.local.supply.platform.logistics.rts\");\nrequest.addApiParameter(\"tradeOrderId\", \"tradeOrderId\");\nrequest.addApiParameter(\"locale\", \"es_ES\");\nrequest.addApiParameter(\"trackingNumber\", \"trackingNumber\");\nrequest.addApiParameter(\"packageId\", \"packageId\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.asf.local.supply.platform.logistics.rts');\n$request->addApiParam('tradeOrderId','tradeOrderId');\n$request->addApiParam('locale','es_ES');\n$request->addApiParam('trackingNumber','trackingNumber');\n$request->addApiParam('packageId','packageId');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.asf.local.supply.platform.logistics.rts\");\nrequest.AddApiParameter(\"tradeOrderId\", \"tradeOrderId\");\nrequest.AddApiParameter(\"locale\", \"es_ES\");\nrequest.AddApiParameter(\"trackingNumber\", \"trackingNumber\");\nrequest.AddApiParameter(\"packageId\", \"packageId\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.asf.local.supply.platform.logistics.rts')\nrequest.add_api_parameter(\"tradeOrderId\", \"tradeOrderId\")\nrequest.add_api_parameter(\"locale\", \"es_ES\")\nrequest.add_api_parameter(\"trackingNumber\", \"trackingNumber\")\nrequest.add_api_parameter(\"packageId\", \"packageId\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.asf.local.supply.platform.logistics.rts')\nrequest.add_api_param('tradeOrderId', 'tradeOrderId')\nrequest.add_api_param('locale', 'es_ES')\nrequest.add_api_param('trackingNumber', 'trackingNumber')\nrequest.add_api_param('packageId', 'packageId')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.asf.local.supply.platform.logistics.rts' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814540246' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tradeOrderId=tradeOrderId' \\\n-d 'locale=es_ES' \\\n-d 'trackingNumber=trackingNumber' \\\n-d 'packageId=packageId' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2858,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_asf_local_supply_platform_logistics_rts_response\": {\n    \"result\": {\n      \"data\": {\n        \"tradeOrderId\": \"tradeOrderId\",\n        \"trackingNumber\": \"trackingNumber\"\n      },\n      \"success\": \" true\",\n      \"errorMessage\": \"errorMessage\",\n      \"errorCode\": \"errorCode\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": {\n      \"tradeOrderId\": \"tradeOrderId\",\n      \"trackingNumber\": \"trackingNumber\"\n    },\n    \"success\": \" true\",\n    \"errorMessage\": \"errorMessage\",\n    \"errorCode\": \"errorCode\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2858
        },
        "endpointParams": {
          "data": [],
          "id": 2859
        },
        "lastModified": "2025-09-16 02:54:43",
        "parameters": {
          "data": [
            {
              "treeId": 4184665,
              "data": [],
              "children": [],
              "name": "tradeOrderId",
              "id": 2859,
              "type": "Number",
              "required": true,
              "desc": "tradeOrderId"
            },
            {
              "treeId": 4184666,
              "data": [],
              "children": [],
              "name": "locale",
              "id": 2859,
              "type": "String",
              "required": true,
              "desc": "locale"
            },
            {
              "treeId": 4184670,
              "data": [],
              "children": [],
              "name": "trackingNumber",
              "id": 2859,
              "type": "String",
              "required": false,
              "desc": "trackingNumber"
            },
            {
              "treeId": 4184671,
              "data": [],
              "children": [],
              "name": "packageId",
              "id": 2859,
              "type": "String",
              "required": false,
              "desc": "packageId"
            }
          ],
          "id": 2859
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1368,
        "desc": "You can use this interface to ship packages that have already been packed for platform logistics orders. After this operation, logistics will come to collect the packages. Please note that this interface should not be used for DBS packages.",
        "outputParameters": {
          "data": [
            {
              "treeId": 4184672,
              "data": [],
              "children": [
                {
                  "treeId": 4184673,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4184674,
                      "data": [],
                      "children": [],
                      "name": "tradeOrderId",
                      "id": 2861,
                      "type": "Number",
                      "required": false,
                      "desc": "tradeOrderId"
                    },
                    {
                      "treeId": 4184675,
                      "data": [],
                      "children": [],
                      "name": "trackingNumber",
                      "id": 2861,
                      "type": "String",
                      "required": false,
                      "desc": "trackingNumber"
                    }
                  ],
                  "name": "data",
                  "id": 2861,
                  "type": "Object",
                  "required": false,
                  "desc": "data"
                },
                {
                  "treeId": 4184676,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2861,
                  "type": "Boolean",
                  "required": false,
                  "desc": " success"
                },
                {
                  "treeId": 4184677,
                  "data": [],
                  "children": [],
                  "name": "errorMessage",
                  "id": 2861,
                  "type": "String",
                  "required": false,
                  "desc": "errorMessage"
                },
                {
                  "treeId": 4184678,
                  "data": [],
                  "children": [],
                  "name": "errorCode",
                  "id": 2861,
                  "type": "String",
                  "required": false,
                  "desc": "errorCode"
                }
              ],
              "name": "result",
              "id": 2861,
              "type": "Object",
              "required": false,
              "desc": "result"
            }
          ],
          "id": 2861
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

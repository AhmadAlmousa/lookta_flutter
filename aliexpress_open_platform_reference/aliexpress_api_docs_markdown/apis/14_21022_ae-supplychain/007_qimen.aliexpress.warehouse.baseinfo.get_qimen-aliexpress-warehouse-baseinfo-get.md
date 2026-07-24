# "qimen.aliexpress.warehouse.baseinfo.get"

- Category: AE-SupplyChain (21022)
- Path: `/qimen/aliexpress/warehouse/baseinfo/get`
- Method: `hsf`
- Doc ID: `1032`
- Latest update: 2022-09-07 10:28:02
- View count at download: 1400
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=%2Fqimen%2Faliexpress%2Fwarehouse%2Fbaseinfo%2Fget&methodType=hsf

## Description

"query warehouse info"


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
| country | String | Yes | 123 |
| warehouseCustomerId | String | Yes | 123 |
| systemType | String | No | 仓系统参数 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | result |
| &nbsp;&nbsp;&nbsp;success | String | No | 接口执行结果，接口出现系统异常的时候返回false |
| &nbsp;&nbsp;&nbsp;errorMessage | String | No | success为false的时候返回错误原因信息 |
| &nbsp;&nbsp;&nbsp;errorCode | String | No | success为false的时候返回错误原因编码 |
| &nbsp;&nbsp;&nbsp;data | Object[] | No | data |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;warehouseName | String | No | 仓名称 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;warehouseCode | String | No | 仓编码 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;warehouseAddress | String | No | 仓地址 |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "result": {
 "data": [
 {
 "warehouseAddress": "xxx",
 "warehouseName": "xxx",
 "warehouseCode": "address1"
 }
 ],
 "success": "true",
 "errorMessage": "x",
 "errorCode": "x"
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "3",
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
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "success",
          "demo": "true",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017867,
          "apiId": "300317",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4017866,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "接口执行结果，接口出现系统异常的时候返回false"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorMessage",
          "demo": "x",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017868,
          "apiId": "300317",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4017866,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "success为false的时候返回错误原因信息"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorCode",
          "demo": "x",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017869,
          "apiId": "300317",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4017866,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "success为false的时候返回错误原因编码"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "3",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "data",
          "required": false,
          "paramType": "9",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [
            {
              "serviceParamHttpType": "3",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "warehouseName",
              "demo": "xxx",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4017871,
              "apiId": "300317",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "warehouseName",
              "parentId": 4017870,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "仓名称"
            },
            {
              "serviceParamHttpType": "3",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "warehouseCode",
              "demo": "address1",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4017872,
              "apiId": "300317",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "warehouseCode",
              "parentId": 4017870,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "仓编码"
            },
            {
              "serviceParamHttpType": "3",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "warehouseAddress",
              "demo": "xxx",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4017873,
              "apiId": "300317",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "warehouseAddress",
              "parentId": 4017870,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "仓地址"
            }
          ],
          "maxListSize": "",
          "id": 4017870,
          "apiId": "300317",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4017866,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "data"
        }
      ],
      "maxListSize": "",
      "id": 4017866,
      "apiId": "300317",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "result",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "result"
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
      "paramName": "country",
      "demo": "123",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017864,
      "apiId": "300317",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "country",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "123"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "warehouseCustomerId",
      "demo": "123",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017865,
      "apiId": "300317",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "warehouseCustomerId",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "123"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "systemType",
      "demo": "oms",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017874,
      "apiId": "300317",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "systemType",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "仓系统参数"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/baseinfo/get\");\nrequest.addApiParameter(\"country\", \"123\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.addApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/baseinfo/get');\n$request->addApiParam('country','123');\n$request->addApiParam('warehouseCustomerId','123');\n$request->addApiParam('systemType','oms');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/baseinfo/get\");\nrequest.AddApiParameter(\"country\", \"123\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.AddApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/baseinfo/get')\nrequest.add_api_parameter(\"country\", \"123\")\nrequest.add_api_parameter(\"warehouseCustomerId\", \"123\")\nrequest.add_api_parameter(\"systemType\", \"oms\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/baseinfo/get')\nrequest.add_api_param('country', '123')\nrequest.add_api_param('warehouseCustomerId', '123')\nrequest.add_api_param('systemType', 'oms')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/qimen/aliexpress/warehouse/baseinfo/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814261604' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'country=123' \\\n-d 'warehouseCustomerId=123' \\\n-d 'systemType=oms' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1303,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"warehouseAddress\": \"xxx\",\n        \"warehouseName\": \"xxx\",\n        \"warehouseCode\": \"address1\"\n      }\n    ],\n    \"success\": \"true\",\n    \"errorMessage\": \"x\",\n    \"errorCode\": \"x\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1032,
    "lastModified": "2022-09-07 10:28:02",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1400,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1032,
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
          "id": 1304
        },
        "title": "\"qimen.aliexpress.warehouse.baseinfo.get\"",
        "path": "/qimen/aliexpress/warehouse/baseinfo/get",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "3",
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
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "success",
                      "demo": "true",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017867,
                      "apiId": "300317",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4017866,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "接口执行结果，接口出现系统异常的时候返回false"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorMessage",
                      "demo": "x",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017868,
                      "apiId": "300317",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4017866,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "success为false的时候返回错误原因信息"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorCode",
                      "demo": "x",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017869,
                      "apiId": "300317",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4017866,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "success为false的时候返回错误原因编码"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "3",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "data",
                      "required": false,
                      "paramType": "9",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [
                        {
                          "serviceParamHttpType": "3",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "warehouseName",
                          "demo": "xxx",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4017871,
                          "apiId": "300317",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "warehouseName",
                          "parentId": 4017870,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "仓名称"
                        },
                        {
                          "serviceParamHttpType": "3",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "warehouseCode",
                          "demo": "address1",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4017872,
                          "apiId": "300317",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "warehouseCode",
                          "parentId": 4017870,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "仓编码"
                        },
                        {
                          "serviceParamHttpType": "3",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "warehouseAddress",
                          "demo": "xxx",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4017873,
                          "apiId": "300317",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "warehouseAddress",
                          "parentId": 4017870,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "仓地址"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4017870,
                      "apiId": "300317",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4017866,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "data"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4017866,
                  "apiId": "300317",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "result",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "result"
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
                  "paramName": "country",
                  "demo": "123",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017864,
                  "apiId": "300317",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "country",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "123"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "warehouseCustomerId",
                  "demo": "123",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017865,
                  "apiId": "300317",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "warehouseCustomerId",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "123"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "systemType",
                  "demo": "oms",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017874,
                  "apiId": "300317",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "systemType",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "仓系统参数"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/baseinfo/get\");\nrequest.addApiParameter(\"country\", \"123\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.addApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/baseinfo/get');\n$request->addApiParam('country','123');\n$request->addApiParam('warehouseCustomerId','123');\n$request->addApiParam('systemType','oms');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/baseinfo/get\");\nrequest.AddApiParameter(\"country\", \"123\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.AddApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/baseinfo/get')\nrequest.add_api_parameter(\"country\", \"123\")\nrequest.add_api_parameter(\"warehouseCustomerId\", \"123\")\nrequest.add_api_parameter(\"systemType\", \"oms\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/baseinfo/get')\nrequest.add_api_param('country', '123')\nrequest.add_api_param('warehouseCustomerId', '123')\nrequest.add_api_param('systemType', 'oms')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/qimen/aliexpress/warehouse/baseinfo/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814261604' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'country=123' \\\n-d 'warehouseCustomerId=123' \\\n-d 'systemType=oms' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1303,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"warehouseAddress\": \"xxx\",\n        \"warehouseName\": \"xxx\",\n        \"warehouseCode\": \"address1\"\n      }\n    ],\n    \"success\": \"true\",\n    \"errorMessage\": \"x\",\n    \"errorCode\": \"x\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1303
        },
        "endpointParams": {
          "data": [],
          "id": 1304
        },
        "lastModified": "2022-09-07 10:28:02",
        "parameters": {
          "data": [
            {
              "treeId": 4017864,
              "data": [],
              "children": [],
              "name": "country",
              "id": 1304,
              "type": "String",
              "required": true,
              "desc": "123"
            },
            {
              "treeId": 4017865,
              "data": [],
              "children": [],
              "name": "warehouseCustomerId",
              "id": 1304,
              "type": "String",
              "required": true,
              "desc": "123"
            },
            {
              "treeId": 4017874,
              "data": [],
              "children": [],
              "name": "systemType",
              "id": 1304,
              "type": "String",
              "required": false,
              "desc": "仓系统参数"
            }
          ],
          "id": 1304
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1400,
        "desc": "\"query warehouse info\"",
        "outputParameters": {
          "data": [
            {
              "treeId": 4017866,
              "data": [],
              "children": [
                {
                  "treeId": 4017867,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1306,
                  "type": "String",
                  "required": false,
                  "desc": "接口执行结果，接口出现系统异常的时候返回false"
                },
                {
                  "treeId": 4017868,
                  "data": [],
                  "children": [],
                  "name": "errorMessage",
                  "id": 1306,
                  "type": "String",
                  "required": false,
                  "desc": "success为false的时候返回错误原因信息"
                },
                {
                  "treeId": 4017869,
                  "data": [],
                  "children": [],
                  "name": "errorCode",
                  "id": 1306,
                  "type": "String",
                  "required": false,
                  "desc": "success为false的时候返回错误原因编码"
                },
                {
                  "treeId": 4017870,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4017871,
                      "data": [],
                      "children": [],
                      "name": "warehouseName",
                      "id": 1306,
                      "type": "String",
                      "required": false,
                      "desc": "仓名称"
                    },
                    {
                      "treeId": 4017872,
                      "data": [],
                      "children": [],
                      "name": "warehouseCode",
                      "id": 1306,
                      "type": "String",
                      "required": false,
                      "desc": "仓编码"
                    },
                    {
                      "treeId": 4017873,
                      "data": [],
                      "children": [],
                      "name": "warehouseAddress",
                      "id": 1306,
                      "type": "String",
                      "required": false,
                      "desc": "仓地址"
                    }
                  ],
                  "name": "data",
                  "id": 1306,
                  "type": "Object[]",
                  "required": false,
                  "desc": "data"
                }
              ],
              "name": "result",
              "id": 1306,
              "type": "Object",
              "required": false,
              "desc": "result"
            }
          ],
          "id": 1306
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

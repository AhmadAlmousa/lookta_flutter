# "qimen.aliexpress.warehouse.logistics.get"

- Category: AE-SupplyChain (21022)
- Path: `/qimen/aliexpress/warehouse/logistics/get`
- Method: `hsf`
- Doc ID: `1029`
- Latest update: 2022-09-06 17:39:52
- View count at download: 954
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=%2Fqimen%2Faliexpress%2Fwarehouse%2Flogistics%2Fget&methodType=hsf

## Description

"query logistics"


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
| warehouseCustomerId | String | Yes | 仓客户id(针对易仓) |
| warehouseCode | String | Yes | 仓code |
| systemType | String | No | 系统类型：wms、oms，易仓专用，其他wms可以不传此字段 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | 返回实体 |
| &nbsp;&nbsp;&nbsp;data | Object[] | No | 具体数据 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;warehouseLogisticsSolutionsName | String | No | 尾程名称 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;warehouseLogisticsSolutionsCode | String | No | 尾程编码 |
| &nbsp;&nbsp;&nbsp;success | String | No | 接口执行结果。执行失败时为false |
| &nbsp;&nbsp;&nbsp;errorMessage | String | No | 报错原因信息 |
| &nbsp;&nbsp;&nbsp;errorCode | String | No | 报错原因编码 |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "result": {
 "data": [
 {
 "warehouseLogisticsSolutionsName": "ADGM - SmartMail Expedited (Economy 2-5 Business Days)-USWC",
 "warehouseLogisticsSolutionsCode": "xxx"
 }
 ],
 "success": "true",
 "errorMessage": "系统异常",
 "errorCode": "system_code"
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
      "demo": "x",
      "required": false,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "3",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "x",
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
              "paramName": "warehouseLogisticsSolutionsName",
              "demo": "ADGM - SmartMail Expedited (Economy 2-5 Business Days)-USWC",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4017880,
              "apiId": "300318",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "warehouseLogisticsSolutionsName",
              "parentId": 4017879,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "尾程名称"
            },
            {
              "serviceParamHttpType": "3",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "warehouseLogisticsSolutionsCode",
              "demo": "xxx",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4017881,
              "apiId": "300318",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "warehouseLogisticsSolutionsCode",
              "parentId": 4017879,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "尾程编码"
            }
          ],
          "maxListSize": "",
          "id": 4017879,
          "apiId": "300318",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4017878,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "具体数据"
        },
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
          "id": 4017882,
          "apiId": "300318",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4017878,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "接口执行结果。执行失败时为false"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorMessage",
          "demo": "系统异常",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017883,
          "apiId": "300318",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4017878,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "报错原因信息"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorCode",
          "demo": "system_code",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017884,
          "apiId": "300318",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4017878,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "报错原因编码"
        }
      ],
      "maxListSize": "",
      "id": 4017878,
      "apiId": "300318",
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
      "desc": "返回实体"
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
      "id": 4017876,
      "apiId": "300318",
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
      "desc": "仓客户id(针对易仓)"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "warehouseCode",
      "demo": "13",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017877,
      "apiId": "300318",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "warehouseCode",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "仓code"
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
      "id": 4017885,
      "apiId": "300318",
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
      "desc": "系统类型：wms、oms，易仓专用，其他wms可以不传此字段"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/logistics/get\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.addApiParameter(\"warehouseCode\", \"13\");\nrequest.addApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/logistics/get');\n$request->addApiParam('warehouseCustomerId','123');\n$request->addApiParam('warehouseCode','13');\n$request->addApiParam('systemType','oms');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/logistics/get\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.AddApiParameter(\"warehouseCode\", \"13\");\nrequest.AddApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/logistics/get')\nrequest.add_api_parameter(\"warehouseCustomerId\", \"123\")\nrequest.add_api_parameter(\"warehouseCode\", \"13\")\nrequest.add_api_parameter(\"systemType\", \"oms\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/logistics/get')\nrequest.add_api_param('warehouseCustomerId', '123')\nrequest.add_api_param('warehouseCode', '13')\nrequest.add_api_param('systemType', 'oms')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/qimen/aliexpress/warehouse/logistics/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814271275' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'warehouseCustomerId=123' \\\n-d 'warehouseCode=13' \\\n-d 'systemType=oms' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1279,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"warehouseLogisticsSolutionsName\": \"ADGM - SmartMail Expedited (Economy 2-5 Business Days)-USWC\",\n        \"warehouseLogisticsSolutionsCode\": \"xxx\"\n      }\n    ],\n    \"success\": \"true\",\n    \"errorMessage\": \"系统异常\",\n    \"errorCode\": \"system_code\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1029,
    "lastModified": "2022-09-06 17:39:52",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 954,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1029,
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
          "id": 1280
        },
        "title": "\"qimen.aliexpress.warehouse.logistics.get\"",
        "path": "/qimen/aliexpress/warehouse/logistics/get",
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
                  "demo": "x",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "3",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "x",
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
                          "paramName": "warehouseLogisticsSolutionsName",
                          "demo": "ADGM - SmartMail Expedited (Economy 2-5 Business Days)-USWC",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4017880,
                          "apiId": "300318",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "warehouseLogisticsSolutionsName",
                          "parentId": 4017879,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "尾程名称"
                        },
                        {
                          "serviceParamHttpType": "3",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "warehouseLogisticsSolutionsCode",
                          "demo": "xxx",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4017881,
                          "apiId": "300318",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "warehouseLogisticsSolutionsCode",
                          "parentId": 4017879,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "尾程编码"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4017879,
                      "apiId": "300318",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4017878,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "具体数据"
                    },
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
                      "id": 4017882,
                      "apiId": "300318",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4017878,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "接口执行结果。执行失败时为false"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorMessage",
                      "demo": "系统异常",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017883,
                      "apiId": "300318",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4017878,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "报错原因信息"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorCode",
                      "demo": "system_code",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017884,
                      "apiId": "300318",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4017878,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "报错原因编码"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4017878,
                  "apiId": "300318",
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
                  "desc": "返回实体"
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
                  "id": 4017876,
                  "apiId": "300318",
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
                  "desc": "仓客户id(针对易仓)"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "warehouseCode",
                  "demo": "13",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017877,
                  "apiId": "300318",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "warehouseCode",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "仓code"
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
                  "id": 4017885,
                  "apiId": "300318",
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
                  "desc": "系统类型：wms、oms，易仓专用，其他wms可以不传此字段"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/logistics/get\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.addApiParameter(\"warehouseCode\", \"13\");\nrequest.addApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/logistics/get');\n$request->addApiParam('warehouseCustomerId','123');\n$request->addApiParam('warehouseCode','13');\n$request->addApiParam('systemType','oms');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/logistics/get\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"123\");\nrequest.AddApiParameter(\"warehouseCode\", \"13\");\nrequest.AddApiParameter(\"systemType\", \"oms\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/logistics/get')\nrequest.add_api_parameter(\"warehouseCustomerId\", \"123\")\nrequest.add_api_parameter(\"warehouseCode\", \"13\")\nrequest.add_api_parameter(\"systemType\", \"oms\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/logistics/get')\nrequest.add_api_param('warehouseCustomerId', '123')\nrequest.add_api_param('warehouseCode', '13')\nrequest.add_api_param('systemType', 'oms')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/qimen/aliexpress/warehouse/logistics/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814271275' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'warehouseCustomerId=123' \\\n-d 'warehouseCode=13' \\\n-d 'systemType=oms' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1279,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"warehouseLogisticsSolutionsName\": \"ADGM - SmartMail Expedited (Economy 2-5 Business Days)-USWC\",\n        \"warehouseLogisticsSolutionsCode\": \"xxx\"\n      }\n    ],\n    \"success\": \"true\",\n    \"errorMessage\": \"系统异常\",\n    \"errorCode\": \"system_code\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1279
        },
        "endpointParams": {
          "data": [],
          "id": 1280
        },
        "lastModified": "2022-09-06 17:39:52",
        "parameters": {
          "data": [
            {
              "treeId": 4017876,
              "data": [],
              "children": [],
              "name": "warehouseCustomerId",
              "id": 1280,
              "type": "String",
              "required": true,
              "desc": "仓客户id(针对易仓)"
            },
            {
              "treeId": 4017877,
              "data": [],
              "children": [],
              "name": "warehouseCode",
              "id": 1280,
              "type": "String",
              "required": true,
              "desc": "仓code"
            },
            {
              "treeId": 4017885,
              "data": [],
              "children": [],
              "name": "systemType",
              "id": 1280,
              "type": "String",
              "required": false,
              "desc": "系统类型：wms、oms，易仓专用，其他wms可以不传此字段"
            }
          ],
          "id": 1280
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 954,
        "desc": "\"query logistics\"",
        "outputParameters": {
          "data": [
            {
              "treeId": 4017878,
              "data": [],
              "children": [
                {
                  "treeId": 4017879,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4017880,
                      "data": [],
                      "children": [],
                      "name": "warehouseLogisticsSolutionsName",
                      "id": 1282,
                      "type": "String",
                      "required": false,
                      "desc": "尾程名称"
                    },
                    {
                      "treeId": 4017881,
                      "data": [],
                      "children": [],
                      "name": "warehouseLogisticsSolutionsCode",
                      "id": 1282,
                      "type": "String",
                      "required": false,
                      "desc": "尾程编码"
                    }
                  ],
                  "name": "data",
                  "id": 1282,
                  "type": "Object[]",
                  "required": false,
                  "desc": "具体数据"
                },
                {
                  "treeId": 4017882,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1282,
                  "type": "String",
                  "required": false,
                  "desc": "接口执行结果。执行失败时为false"
                },
                {
                  "treeId": 4017883,
                  "data": [],
                  "children": [],
                  "name": "errorMessage",
                  "id": 1282,
                  "type": "String",
                  "required": false,
                  "desc": "报错原因信息"
                },
                {
                  "treeId": 4017884,
                  "data": [],
                  "children": [],
                  "name": "errorCode",
                  "id": 1282,
                  "type": "String",
                  "required": false,
                  "desc": "报错原因编码"
                }
              ],
              "name": "result",
              "id": 1282,
              "type": "Object",
              "required": false,
              "desc": "返回实体"
            }
          ],
          "id": 1282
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

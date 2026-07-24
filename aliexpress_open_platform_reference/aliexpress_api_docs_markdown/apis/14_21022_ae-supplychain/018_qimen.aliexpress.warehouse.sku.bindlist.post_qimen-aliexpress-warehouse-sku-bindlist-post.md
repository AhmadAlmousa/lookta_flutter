# "qimen.aliexpress.warehouse.sku.bindlist.post"

- Category: AE-SupplyChain (21022)
- Path: `/qimen/aliexpress/warehouse/sku/bindlist/post`
- Method: `hsf`
- Doc ID: `1030`
- Latest update: 2022-09-06 17:39:55
- View count at download: 924
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=%2Fqimen%2Faliexpress%2Fwarehouse%2Fsku%2Fbindlist%2Fpost&methodType=hsf

## Description

"add sku bindlist"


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
| systemType | String | Yes | systemType |
| warehouseCustomerId | String | Yes | warehouseCustomerId |
| goodsOwnerId | String | Yes | goodsOwnerId |
| skuBindList | String | Yes | skuBindList |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | result |
| &nbsp;&nbsp;&nbsp;success | Boolean | No | true |
| &nbsp;&nbsp;&nbsp;errorMessage | String | No | errorMessage |
| &nbsp;&nbsp;&nbsp;errorCode | String | No | errorMessage |
| &nbsp;&nbsp;&nbsp;data | Boolean | No | true |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "result": {
 "data": "true",
 "success": "true",
 "errorMessage": "errorMessage",
 "errorCode": "errorMessage"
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
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017227,
          "apiId": "300303",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4017226,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "true"
        },
        {
          "serviceParamHttpType": "3",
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
          "id": 4017228,
          "apiId": "300303",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4017226,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "errorMessage"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorCode",
          "demo": "errorMessage",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017229,
          "apiId": "300303",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4017226,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "errorMessage"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "true",
          "required": false,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017230,
          "apiId": "300303",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4017226,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "true"
        }
      ],
      "maxListSize": "",
      "id": 4017226,
      "apiId": "300303",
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
      "paramName": "systemType",
      "demo": "systemType",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017218,
      "apiId": "300303",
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
      "desc": "systemType"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "warehouseCustomerId",
      "demo": "warehouseCustomerId",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017219,
      "apiId": "300303",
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
      "desc": "warehouseCustomerId"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "goodsOwnerId",
      "demo": "goodsOwnerId",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017220,
      "apiId": "300303",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "goodsOwnerId",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "goodsOwnerId"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "skuBindList",
      "demo": "skuBindList",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017221,
      "apiId": "300303",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "skuBindList",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "skuBindList"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/sku/bindlist/post\");\nrequest.addApiParameter(\"systemType\", \"systemType\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"warehouseCustomerId\");\nrequest.addApiParameter(\"goodsOwnerId\", \"goodsOwnerId\");\nrequest.addApiParameter(\"skuBindList\", \"skuBindList\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/sku/bindlist/post');\n$request->addApiParam('systemType','systemType');\n$request->addApiParam('warehouseCustomerId','warehouseCustomerId');\n$request->addApiParam('goodsOwnerId','goodsOwnerId');\n$request->addApiParam('skuBindList','skuBindList');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/sku/bindlist/post\");\nrequest.AddApiParameter(\"systemType\", \"systemType\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"warehouseCustomerId\");\nrequest.AddApiParameter(\"goodsOwnerId\", \"goodsOwnerId\");\nrequest.AddApiParameter(\"skuBindList\", \"skuBindList\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/sku/bindlist/post')\nrequest.add_api_parameter(\"systemType\", \"systemType\")\nrequest.add_api_parameter(\"warehouseCustomerId\", \"warehouseCustomerId\")\nrequest.add_api_parameter(\"goodsOwnerId\", \"goodsOwnerId\")\nrequest.add_api_parameter(\"skuBindList\", \"skuBindList\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/sku/bindlist/post')\nrequest.add_api_param('systemType', 'systemType')\nrequest.add_api_param('warehouseCustomerId', 'warehouseCustomerId')\nrequest.add_api_param('goodsOwnerId', 'goodsOwnerId')\nrequest.add_api_param('skuBindList', 'skuBindList')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/qimen/aliexpress/warehouse/sku/bindlist/post' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814275144' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'systemType=systemType' \\\n-d 'warehouseCustomerId=warehouseCustomerId' \\\n-d 'goodsOwnerId=goodsOwnerId' \\\n-d 'skuBindList=skuBindList' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1275,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": \"true\",\n    \"success\": \"true\",\n    \"errorMessage\": \"errorMessage\",\n    \"errorCode\": \"errorMessage\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1030,
    "lastModified": "2022-09-06 17:39:55",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 924,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1030,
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
          "id": 1276
        },
        "title": "\"qimen.aliexpress.warehouse.sku.bindlist.post\"",
        "path": "/qimen/aliexpress/warehouse/sku/bindlist/post",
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
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017227,
                      "apiId": "300303",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4017226,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "true"
                    },
                    {
                      "serviceParamHttpType": "3",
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
                      "id": 4017228,
                      "apiId": "300303",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4017226,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "errorMessage"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorCode",
                      "demo": "errorMessage",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017229,
                      "apiId": "300303",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4017226,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "errorMessage"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "true",
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017230,
                      "apiId": "300303",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4017226,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "true"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4017226,
                  "apiId": "300303",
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
                  "paramName": "systemType",
                  "demo": "systemType",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017218,
                  "apiId": "300303",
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
                  "desc": "systemType"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "warehouseCustomerId",
                  "demo": "warehouseCustomerId",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017219,
                  "apiId": "300303",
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
                  "desc": "warehouseCustomerId"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "goodsOwnerId",
                  "demo": "goodsOwnerId",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017220,
                  "apiId": "300303",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "goodsOwnerId",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "goodsOwnerId"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "skuBindList",
                  "demo": "skuBindList",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017221,
                  "apiId": "300303",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "skuBindList",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "skuBindList"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/sku/bindlist/post\");\nrequest.addApiParameter(\"systemType\", \"systemType\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"warehouseCustomerId\");\nrequest.addApiParameter(\"goodsOwnerId\", \"goodsOwnerId\");\nrequest.addApiParameter(\"skuBindList\", \"skuBindList\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/sku/bindlist/post');\n$request->addApiParam('systemType','systemType');\n$request->addApiParam('warehouseCustomerId','warehouseCustomerId');\n$request->addApiParam('goodsOwnerId','goodsOwnerId');\n$request->addApiParam('skuBindList','skuBindList');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/sku/bindlist/post\");\nrequest.AddApiParameter(\"systemType\", \"systemType\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"warehouseCustomerId\");\nrequest.AddApiParameter(\"goodsOwnerId\", \"goodsOwnerId\");\nrequest.AddApiParameter(\"skuBindList\", \"skuBindList\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/sku/bindlist/post')\nrequest.add_api_parameter(\"systemType\", \"systemType\")\nrequest.add_api_parameter(\"warehouseCustomerId\", \"warehouseCustomerId\")\nrequest.add_api_parameter(\"goodsOwnerId\", \"goodsOwnerId\")\nrequest.add_api_parameter(\"skuBindList\", \"skuBindList\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/sku/bindlist/post')\nrequest.add_api_param('systemType', 'systemType')\nrequest.add_api_param('warehouseCustomerId', 'warehouseCustomerId')\nrequest.add_api_param('goodsOwnerId', 'goodsOwnerId')\nrequest.add_api_param('skuBindList', 'skuBindList')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/qimen/aliexpress/warehouse/sku/bindlist/post' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814275144' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'systemType=systemType' \\\n-d 'warehouseCustomerId=warehouseCustomerId' \\\n-d 'goodsOwnerId=goodsOwnerId' \\\n-d 'skuBindList=skuBindList' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1275,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": \"true\",\n    \"success\": \"true\",\n    \"errorMessage\": \"errorMessage\",\n    \"errorCode\": \"errorMessage\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1275
        },
        "endpointParams": {
          "data": [],
          "id": 1276
        },
        "lastModified": "2022-09-06 17:39:55",
        "parameters": {
          "data": [
            {
              "treeId": 4017218,
              "data": [],
              "children": [],
              "name": "systemType",
              "id": 1276,
              "type": "String",
              "required": true,
              "desc": "systemType"
            },
            {
              "treeId": 4017219,
              "data": [],
              "children": [],
              "name": "warehouseCustomerId",
              "id": 1276,
              "type": "String",
              "required": true,
              "desc": "warehouseCustomerId"
            },
            {
              "treeId": 4017220,
              "data": [],
              "children": [],
              "name": "goodsOwnerId",
              "id": 1276,
              "type": "String",
              "required": true,
              "desc": "goodsOwnerId"
            },
            {
              "treeId": 4017221,
              "data": [],
              "children": [],
              "name": "skuBindList",
              "id": 1276,
              "type": "String",
              "required": true,
              "desc": "skuBindList"
            }
          ],
          "id": 1276
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 924,
        "desc": "\"add sku bindlist\"",
        "outputParameters": {
          "data": [
            {
              "treeId": 4017226,
              "data": [],
              "children": [
                {
                  "treeId": 4017227,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1278,
                  "type": "Boolean",
                  "required": false,
                  "desc": "true"
                },
                {
                  "treeId": 4017228,
                  "data": [],
                  "children": [],
                  "name": "errorMessage",
                  "id": 1278,
                  "type": "String",
                  "required": false,
                  "desc": "errorMessage"
                },
                {
                  "treeId": 4017229,
                  "data": [],
                  "children": [],
                  "name": "errorCode",
                  "id": 1278,
                  "type": "String",
                  "required": false,
                  "desc": "errorMessage"
                },
                {
                  "treeId": 4017230,
                  "data": [],
                  "children": [],
                  "name": "data",
                  "id": 1278,
                  "type": "Boolean",
                  "required": false,
                  "desc": "true"
                }
              ],
              "name": "result",
              "id": 1278,
              "type": "Object",
              "required": false,
              "desc": "result"
            }
          ],
          "id": 1278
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

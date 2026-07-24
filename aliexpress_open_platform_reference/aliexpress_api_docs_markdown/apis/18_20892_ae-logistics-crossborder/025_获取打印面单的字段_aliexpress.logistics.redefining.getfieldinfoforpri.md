# 获取打印面单的字段

- Category: AE-logistics-crossborder (20892)
- Path: `aliexpress.logistics.redefining.getfieldinfoforprint`
- Method: `GET/POST`
- Doc ID: `667`
- Latest update: 2022-04-07 16:12:20
- View count at download: 2108
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20892&path=aliexpress.logistics.redefining.getfieldinfoforprint&methodType=GET%2FPOST

## Description

获取打印面单的字段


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
| international_logistics_id | String | No | Package tracking number or logistics number |
| id | Number | No | Logistics Order Number |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | 12345 |
| &nbsp;&nbsp;&nbsp;zoning_code | String | No | Partition code |
| &nbsp;&nbsp;&nbsp;print_presorting | Boolean | No | Whether to print the sort code |
| &nbsp;&nbsp;&nbsp;success | Boolean | No | success |
| &nbsp;&nbsp;&nbsp;presorting_code | String | No | PresortingCode |
| &nbsp;&nbsp;&nbsp;error_desc | String | No | Call the error description message |
| &nbsp;&nbsp;&nbsp;trade_order_id | Number | No | Transaction order number |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_logistics_redefining_getfieldinfoforprint_response": {
 "result": {
 "zoning_code": "R1",
 "success": "true",
 "error_desc": "Error message",
 "trade_order_id": "3400339439434",
 "presorting_code": "2032390060",
 "print_presorting": "true"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "zoning_code": "R1",
 "success": "true",
 "error_desc": "Error message",
 "trade_order_id": "3400339439434",
 "presorting_code": "2032390060",
 "print_presorting": "true"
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
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result",
      "demo": "12345",
      "required": false,
      "paramType": "4",
      "mappingValue": "result",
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
          "paramName": "zoning_code",
          "demo": "R1",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->zoning_code",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948992,
          "apiId": "150370",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "zoningCode",
          "parentId": 948988,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Partition code\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "print_presorting",
          "demo": "true",
          "required": false,
          "paramType": "3",
          "mappingValue": "result->print_presorting",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948993,
          "apiId": "150370",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "printPresorting",
          "parentId": 948988,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Whether to print the sort code\"}]"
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
          "required": false,
          "paramType": "3",
          "mappingValue": "result->success",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948994,
          "apiId": "150370",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 948988,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"success\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "presorting_code",
          "demo": "2032390060",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->presorting_code",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948989,
          "apiId": "150370",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "presortingCode",
          "parentId": 948988,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"PresortingCode\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_desc",
          "demo": "Error message",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->error_desc",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948990,
          "apiId": "150370",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorDesc",
          "parentId": 948988,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Call the error description message\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "trade_order_id",
          "demo": "3400339439434",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->trade_order_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948991,
          "apiId": "150370",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "tradeOrderId",
          "parentId": 948988,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"Transaction order number\"}]"
        }
      ],
      "maxListSize": "",
      "id": 948988,
      "apiId": "150370",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.logistics.AeopWarehouseOrderPrintFieldResponse",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"12345\"}]"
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
      "paramName": "international_logistics_id",
      "demo": "UR837927903YP",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 948986,
      "apiId": "150370",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "internationalLogisticsId",
      "parentId": 948985,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"Package tracking number or logistics number\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "id",
      "demo": "3000001",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 948987,
      "apiId": "150370",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "id",
      "parentId": 948985,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"Logistics Order Number\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.getfieldinfoforprint\");\nrequest.addApiParameter(\"international_logistics_id\", \"UR837927903YP\");\nrequest.addApiParameter(\"id\", \"3000001\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.getfieldinfoforprint');\n$request->addApiParam('international_logistics_id','UR837927903YP');\n$request->addApiParam('id','3000001');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.getfieldinfoforprint\");\nrequest.AddApiParameter(\"international_logistics_id\", \"UR837927903YP\");\nrequest.AddApiParameter(\"id\", \"3000001\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.getfieldinfoforprint')\nrequest.add_api_parameter(\"international_logistics_id\", \"UR837927903YP\")\nrequest.add_api_parameter(\"id\", \"3000001\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.getfieldinfoforprint')\nrequest.add_api_param('international_logistics_id', 'UR837927903YP')\nrequest.add_api_param('id', '3000001')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.logistics.redefining.getfieldinfoforprint' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814447465' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'international_logistics_id=UR837927903YP' \\\n-d 'id=3000001' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 367,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_redefining_getfieldinfoforprint_response\": {\n    \"result\": {\n      \"zoning_code\": \"R1\",\n      \"success\": \"true\",\n      \"error_desc\": \"Error message\",\n      \"trade_order_id\": \"3400339439434\",\n      \"presorting_code\": \"2032390060\",\n      \"print_presorting\": \"true\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"zoning_code\": \"R1\",\n    \"success\": \"true\",\n    \"error_desc\": \"Error message\",\n    \"trade_order_id\": \"3400339439434\",\n    \"presorting_code\": \"2032390060\",\n    \"print_presorting\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 667,
    "lastModified": "2022-04-07 16:12:20",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2108,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 667,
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
          "id": 368
        },
        "title": "获取打印面单的字段",
        "path": "aliexpress.logistics.redefining.getfieldinfoforprint",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result",
                  "demo": "12345",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "result",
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
                      "paramName": "zoning_code",
                      "demo": "R1",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->zoning_code",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948992,
                      "apiId": "150370",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "zoningCode",
                      "parentId": 948988,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Partition code\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "print_presorting",
                      "demo": "true",
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "result->print_presorting",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948993,
                      "apiId": "150370",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "printPresorting",
                      "parentId": 948988,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Whether to print the sort code\"}]"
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
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "result->success",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948994,
                      "apiId": "150370",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 948988,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"success\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "presorting_code",
                      "demo": "2032390060",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->presorting_code",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948989,
                      "apiId": "150370",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "presortingCode",
                      "parentId": 948988,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"PresortingCode\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_desc",
                      "demo": "Error message",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->error_desc",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948990,
                      "apiId": "150370",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorDesc",
                      "parentId": 948988,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Call the error description message\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "trade_order_id",
                      "demo": "3400339439434",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->trade_order_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948991,
                      "apiId": "150370",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "tradeOrderId",
                      "parentId": 948988,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"Transaction order number\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 948988,
                  "apiId": "150370",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.logistics.AeopWarehouseOrderPrintFieldResponse",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"12345\"}]"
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
                  "paramName": "international_logistics_id",
                  "demo": "UR837927903YP",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 948986,
                  "apiId": "150370",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "internationalLogisticsId",
                  "parentId": 948985,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Package tracking number or logistics number\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "id",
                  "demo": "3000001",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 948987,
                  "apiId": "150370",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "id",
                  "parentId": 948985,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"Logistics Order Number\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.getfieldinfoforprint\");\nrequest.addApiParameter(\"international_logistics_id\", \"UR837927903YP\");\nrequest.addApiParameter(\"id\", \"3000001\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.getfieldinfoforprint');\n$request->addApiParam('international_logistics_id','UR837927903YP');\n$request->addApiParam('id','3000001');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.getfieldinfoforprint\");\nrequest.AddApiParameter(\"international_logistics_id\", \"UR837927903YP\");\nrequest.AddApiParameter(\"id\", \"3000001\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.getfieldinfoforprint')\nrequest.add_api_parameter(\"international_logistics_id\", \"UR837927903YP\")\nrequest.add_api_parameter(\"id\", \"3000001\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.getfieldinfoforprint')\nrequest.add_api_param('international_logistics_id', 'UR837927903YP')\nrequest.add_api_param('id', '3000001')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.logistics.redefining.getfieldinfoforprint' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814447465' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'international_logistics_id=UR837927903YP' \\\n-d 'id=3000001' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 367,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_redefining_getfieldinfoforprint_response\": {\n    \"result\": {\n      \"zoning_code\": \"R1\",\n      \"success\": \"true\",\n      \"error_desc\": \"Error message\",\n      \"trade_order_id\": \"3400339439434\",\n      \"presorting_code\": \"2032390060\",\n      \"print_presorting\": \"true\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"zoning_code\": \"R1\",\n    \"success\": \"true\",\n    \"error_desc\": \"Error message\",\n    \"trade_order_id\": \"3400339439434\",\n    \"presorting_code\": \"2032390060\",\n    \"print_presorting\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 367
        },
        "endpointParams": {
          "data": [],
          "id": 368
        },
        "lastModified": "2022-04-07 16:12:20",
        "parameters": {
          "data": [
            {
              "treeId": 948986,
              "data": [],
              "children": [],
              "name": "international_logistics_id",
              "id": 368,
              "type": "String",
              "required": false,
              "desc": "Package tracking number or logistics number"
            },
            {
              "treeId": 948987,
              "data": [],
              "children": [],
              "name": "id",
              "id": 368,
              "type": "Number",
              "required": false,
              "desc": "Logistics Order Number"
            }
          ],
          "id": 368
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2108,
        "desc": "获取打印面单的字段",
        "outputParameters": {
          "data": [
            {
              "treeId": 948988,
              "data": [],
              "children": [
                {
                  "treeId": 948992,
                  "data": [],
                  "children": [],
                  "name": "zoning_code",
                  "id": 771,
                  "type": "String",
                  "required": false,
                  "desc": "Partition code"
                },
                {
                  "treeId": 948993,
                  "data": [],
                  "children": [],
                  "name": "print_presorting",
                  "id": 771,
                  "type": "Boolean",
                  "required": false,
                  "desc": "Whether to print the sort code"
                },
                {
                  "treeId": 948994,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 771,
                  "type": "Boolean",
                  "required": false,
                  "desc": "success"
                },
                {
                  "treeId": 948989,
                  "data": [],
                  "children": [],
                  "name": "presorting_code",
                  "id": 771,
                  "type": "String",
                  "required": false,
                  "desc": "PresortingCode"
                },
                {
                  "treeId": 948990,
                  "data": [],
                  "children": [],
                  "name": "error_desc",
                  "id": 771,
                  "type": "String",
                  "required": false,
                  "desc": "Call the error description message"
                },
                {
                  "treeId": 948991,
                  "data": [],
                  "children": [],
                  "name": "trade_order_id",
                  "id": 771,
                  "type": "Number",
                  "required": false,
                  "desc": "Transaction order number"
                }
              ],
              "name": "result",
              "id": 771,
              "type": "Object",
              "required": false,
              "desc": "12345"
            }
          ],
          "id": 771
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

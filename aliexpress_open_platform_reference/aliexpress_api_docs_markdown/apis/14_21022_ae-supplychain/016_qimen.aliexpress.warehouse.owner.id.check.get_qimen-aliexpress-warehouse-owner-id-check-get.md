# "qimen.aliexpress.warehouse.owner.id.check.get"

- Category: AE-SupplyChain (21022)
- Path: `/qimen/aliexpress/warehouse/owner/id/check/get`
- Method: `hsf`
- Doc ID: `1070`
- Latest update: 2022-09-19 18:00:32
- View count at download: 923
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=%2Fqimen%2Faliexpress%2Fwarehouse%2Fowner%2Fid%2Fcheck%2Fget&methodType=hsf

## Description

"none"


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
| systemType | String | No | 非必填，系统类型：wms、oms，易仓专用，其他wms可以不传此字段，用来标识调用易仓的是新的wms系统还是老的oms系统 |
| warehouseCustomerId | String | Yes | 千象用来标识哪个服务商 |
| goodsOwnerId | String | Yes | 货主代码（客户代码） |
| ownerToken | String | Yes | 当前货主代码对应的wms系统的tocken或者密码字段 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | 数据结构 |
| &nbsp;&nbsp;&nbsp;success | Boolean | No | 执行结果 |
| &nbsp;&nbsp;&nbsp;errorMessage | String | No | 错误信息 |
| &nbsp;&nbsp;&nbsp;errorCode | String | No | wms系统自己定义的异常code |
| &nbsp;&nbsp;&nbsp;data | Object | No | 数据结构 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;checkResult | Boolean | No | 必填，校验结果，true为校验通过，false为校验失败 |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "result": {
 "data": {
 "checkResult": "true"
 },
 "success": "true",
 "errorMessage": "error",
 "errorCode": "error"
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
          "id": 4017892,
          "apiId": "300319",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4017891,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "执行结果"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorMessage",
          "demo": "error",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017893,
          "apiId": "300319",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4017891,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "错误信息"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "errorCode",
          "demo": "error",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4017894,
          "apiId": "300319",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4017891,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "wms系统自己定义的异常code"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "2",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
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
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "checkResult",
              "demo": "true",
              "required": false,
              "paramType": "3",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4017896,
              "apiId": "300319",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "checkResult",
              "parentId": 4017895,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "必填，校验结果，true为校验通过，false为校验失败"
            }
          ],
          "maxListSize": "",
          "id": 4017895,
          "apiId": "300319",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4017891,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "数据结构"
        }
      ],
      "maxListSize": "",
      "id": 4017891,
      "apiId": "300319",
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
      "desc": "数据结构"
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
      "demo": "oms",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017887,
      "apiId": "300319",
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
      "desc": "非必填，系统类型：wms、oms，易仓专用，其他wms可以不传此字段，用来标识调用易仓的是新的wms系统还是老的oms系统"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "warehouseCustomerId",
      "demo": "qian_xiang_box",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017888,
      "apiId": "300319",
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
      "desc": "千象用来标识哪个服务商"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "goodsOwnerId",
      "demo": "test",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017889,
      "apiId": "300319",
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
      "desc": "货主代码（客户代码）"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "ownerToken",
      "demo": "test",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4017890,
      "apiId": "300319",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "token",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "当前货主代码对应的wms系统的tocken或者密码字段"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/owner/id/check/get\");\nrequest.addApiParameter(\"systemType\", \"oms\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"qian_xiang_box\");\nrequest.addApiParameter(\"goodsOwnerId\", \"test\");\nrequest.addApiParameter(\"ownerToken\", \"test\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/owner/id/check/get');\n$request->addApiParam('systemType','oms');\n$request->addApiParam('warehouseCustomerId','qian_xiang_box');\n$request->addApiParam('goodsOwnerId','test');\n$request->addApiParam('ownerToken','test');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/owner/id/check/get\");\nrequest.AddApiParameter(\"systemType\", \"oms\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"qian_xiang_box\");\nrequest.AddApiParameter(\"goodsOwnerId\", \"test\");\nrequest.AddApiParameter(\"ownerToken\", \"test\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/owner/id/check/get')\nrequest.add_api_parameter(\"systemType\", \"oms\")\nrequest.add_api_parameter(\"warehouseCustomerId\", \"qian_xiang_box\")\nrequest.add_api_parameter(\"goodsOwnerId\", \"test\")\nrequest.add_api_parameter(\"ownerToken\", \"test\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/owner/id/check/get')\nrequest.add_api_param('systemType', 'oms')\nrequest.add_api_param('warehouseCustomerId', 'qian_xiang_box')\nrequest.add_api_param('goodsOwnerId', 'test')\nrequest.add_api_param('ownerToken', 'test')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/qimen/aliexpress/warehouse/owner/id/check/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814272481' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'systemType=oms' \\\n-d 'warehouseCustomerId=qian_xiang_box' \\\n-d 'goodsOwnerId=test' \\\n-d 'ownerToken=test' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1351,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": {\n      \"checkResult\": \"true\"\n    },\n    \"success\": \"true\",\n    \"errorMessage\": \"error\",\n    \"errorCode\": \"error\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1070,
    "lastModified": "2022-09-19 18:00:32",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 923,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1070,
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
          "id": 1352
        },
        "title": "\"qimen.aliexpress.warehouse.owner.id.check.get\"",
        "path": "/qimen/aliexpress/warehouse/owner/id/check/get",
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
                      "id": 4017892,
                      "apiId": "300319",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4017891,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "执行结果"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorMessage",
                      "demo": "error",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017893,
                      "apiId": "300319",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4017891,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "错误信息"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "errorCode",
                      "demo": "error",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4017894,
                      "apiId": "300319",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4017891,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "wms系统自己定义的异常code"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "2",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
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
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "checkResult",
                          "demo": "true",
                          "required": false,
                          "paramType": "3",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4017896,
                          "apiId": "300319",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "checkResult",
                          "parentId": 4017895,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "必填，校验结果，true为校验通过，false为校验失败"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4017895,
                      "apiId": "300319",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4017891,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "数据结构"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4017891,
                  "apiId": "300319",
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
                  "desc": "数据结构"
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
                  "demo": "oms",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017887,
                  "apiId": "300319",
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
                  "desc": "非必填，系统类型：wms、oms，易仓专用，其他wms可以不传此字段，用来标识调用易仓的是新的wms系统还是老的oms系统"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "warehouseCustomerId",
                  "demo": "qian_xiang_box",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017888,
                  "apiId": "300319",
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
                  "desc": "千象用来标识哪个服务商"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "goodsOwnerId",
                  "demo": "test",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017889,
                  "apiId": "300319",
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
                  "desc": "货主代码（客户代码）"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "ownerToken",
                  "demo": "test",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4017890,
                  "apiId": "300319",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "token",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "当前货主代码对应的wms系统的tocken或者密码字段"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/qimen/aliexpress/warehouse/owner/id/check/get\");\nrequest.addApiParameter(\"systemType\", \"oms\");\nrequest.addApiParameter(\"warehouseCustomerId\", \"qian_xiang_box\");\nrequest.addApiParameter(\"goodsOwnerId\", \"test\");\nrequest.addApiParameter(\"ownerToken\", \"test\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/qimen/aliexpress/warehouse/owner/id/check/get');\n$request->addApiParam('systemType','oms');\n$request->addApiParam('warehouseCustomerId','qian_xiang_box');\n$request->addApiParam('goodsOwnerId','test');\n$request->addApiParam('ownerToken','test');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/qimen/aliexpress/warehouse/owner/id/check/get\");\nrequest.AddApiParameter(\"systemType\", \"oms\");\nrequest.AddApiParameter(\"warehouseCustomerId\", \"qian_xiang_box\");\nrequest.AddApiParameter(\"goodsOwnerId\", \"test\");\nrequest.AddApiParameter(\"ownerToken\", \"test\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/qimen/aliexpress/warehouse/owner/id/check/get')\nrequest.add_api_parameter(\"systemType\", \"oms\")\nrequest.add_api_parameter(\"warehouseCustomerId\", \"qian_xiang_box\")\nrequest.add_api_parameter(\"goodsOwnerId\", \"test\")\nrequest.add_api_parameter(\"ownerToken\", \"test\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/qimen/aliexpress/warehouse/owner/id/check/get')\nrequest.add_api_param('systemType', 'oms')\nrequest.add_api_param('warehouseCustomerId', 'qian_xiang_box')\nrequest.add_api_param('goodsOwnerId', 'test')\nrequest.add_api_param('ownerToken', 'test')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/qimen/aliexpress/warehouse/owner/id/check/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814272481' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'systemType=oms' \\\n-d 'warehouseCustomerId=qian_xiang_box' \\\n-d 'goodsOwnerId=test' \\\n-d 'ownerToken=test' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1351,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": {\n      \"checkResult\": \"true\"\n    },\n    \"success\": \"true\",\n    \"errorMessage\": \"error\",\n    \"errorCode\": \"error\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1351
        },
        "endpointParams": {
          "data": [],
          "id": 1352
        },
        "lastModified": "2022-09-19 18:00:32",
        "parameters": {
          "data": [
            {
              "treeId": 4017887,
              "data": [],
              "children": [],
              "name": "systemType",
              "id": 1352,
              "type": "String",
              "required": false,
              "desc": "非必填，系统类型：wms、oms，易仓专用，其他wms可以不传此字段，用来标识调用易仓的是新的wms系统还是老的oms系统"
            },
            {
              "treeId": 4017888,
              "data": [],
              "children": [],
              "name": "warehouseCustomerId",
              "id": 1352,
              "type": "String",
              "required": true,
              "desc": "千象用来标识哪个服务商"
            },
            {
              "treeId": 4017889,
              "data": [],
              "children": [],
              "name": "goodsOwnerId",
              "id": 1352,
              "type": "String",
              "required": true,
              "desc": "货主代码（客户代码）"
            },
            {
              "treeId": 4017890,
              "data": [],
              "children": [],
              "name": "ownerToken",
              "id": 1352,
              "type": "String",
              "required": true,
              "desc": "当前货主代码对应的wms系统的tocken或者密码字段"
            }
          ],
          "id": 1352
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 923,
        "desc": "\"none\"",
        "outputParameters": {
          "data": [
            {
              "treeId": 4017891,
              "data": [],
              "children": [
                {
                  "treeId": 4017892,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1354,
                  "type": "Boolean",
                  "required": false,
                  "desc": "执行结果"
                },
                {
                  "treeId": 4017893,
                  "data": [],
                  "children": [],
                  "name": "errorMessage",
                  "id": 1354,
                  "type": "String",
                  "required": false,
                  "desc": "错误信息"
                },
                {
                  "treeId": 4017894,
                  "data": [],
                  "children": [],
                  "name": "errorCode",
                  "id": 1354,
                  "type": "String",
                  "required": false,
                  "desc": "wms系统自己定义的异常code"
                },
                {
                  "treeId": 4017895,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4017896,
                      "data": [],
                      "children": [],
                      "name": "checkResult",
                      "id": 1354,
                      "type": "Boolean",
                      "required": false,
                      "desc": "必填，校验结果，true为校验通过，false为校验失败"
                    }
                  ],
                  "name": "data",
                  "id": 1354,
                  "type": "Object",
                  "required": false,
                  "desc": "数据结构"
                }
              ],
              "name": "result",
              "id": 1354,
              "type": "Object",
              "required": false,
              "desc": "数据结构"
            }
          ],
          "id": 1354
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

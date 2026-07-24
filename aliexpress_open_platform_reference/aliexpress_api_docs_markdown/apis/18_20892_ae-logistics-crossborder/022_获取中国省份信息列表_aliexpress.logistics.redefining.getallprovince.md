# 获取中国省份信息列表

- Category: AE-logistics-crossborder (20892)
- Path: `aliexpress.logistics.redefining.getallprovince`
- Method: `GET/POST`
- Doc ID: `646`
- Latest update: 2022-04-07 15:56:00
- View count at download: 1396
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20892&path=aliexpress.logistics.redefining.getallprovince&methodType=GET%2FPOST

## Description

获取中国省份信息列表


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

_None documented._


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result_list | Object[] | No | result |
| &nbsp;&nbsp;&nbsp;py_diplay_name | String | No | pyDiplayName |
| &nbsp;&nbsp;&nbsp;cn_diplay_name | String | No | cnDiplayName |
| &nbsp;&nbsp;&nbsp;area_id | Number | No | areaId |
| error_desc | String | No | error description |
| is_success | Boolean | No | is success |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_logistics_redefining_getallprovince_response": {
 "error_desc": "System error",
 "result_list": [
 {
 "py_diplay_name": "an hui sheng",
 "cn_diplay_name": "安徽省",
 "area_id": "340000"
 }
 ],
 "is_success": "true"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "error_desc": "System error",
 "result_list": [
 {
 "py_diplay_name": "an hui sheng",
 "cn_diplay_name": "安徽省",
 "area_id": "340000"
 }
 ],
 "is_success": "true",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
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
          "paramName": "py_diplay_name",
          "demo": "an hui sheng",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->py_diplay_name",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948915,
          "apiId": "150368",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "pyDiplayName",
          "parentId": 948914,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"pyDiplayName\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "cn_diplay_name",
          "demo": "安徽省",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->result_list->cn_diplay_name",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948916,
          "apiId": "150368",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "cnDiplayName",
          "parentId": 948914,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"cnDiplayName\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "area_id",
          "demo": "340000",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->result_list->area_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 948917,
          "apiId": "150368",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "areaId",
          "parentId": 948914,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"areaId\"}]"
        }
      ],
      "maxListSize": "",
      "id": 948914,
      "apiId": "150368",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "result",
      "parentId": 948913,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.List",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "error_desc",
      "demo": "System error",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->error_desc",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 948918,
      "apiId": "150368",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorDesc",
      "parentId": 948913,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"error description\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "is_success",
      "demo": "true",
      "required": false,
      "paramType": "3",
      "mappingValue": "result->is_success",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 948919,
      "apiId": "150368",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "isSuccess",
      "parentId": 948913,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"is success\"}]"
    }
  ],
  "input": [],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.getallprovince\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.getallprovince');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.getallprovince\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.getallprovince')\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.getallprovince')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.logistics.redefining.getallprovince' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814444227' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
      "lang": "CURL"
    }
  ],
  "id": 277,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_redefining_getallprovince_response\": {\n    \"error_desc\": \"System error\",\n    \"result_list\": [\n      {\n        \"py_diplay_name\": \"an hui sheng\",\n        \"cn_diplay_name\": \"安徽省\",\n        \"area_id\": \"340000\"\n      }\n    ],\n    \"is_success\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"error_desc\": \"System error\",\n  \"result_list\": [\n    {\n      \"py_diplay_name\": \"an hui sheng\",\n      \"cn_diplay_name\": \"安徽省\",\n      \"area_id\": \"340000\"\n    }\n  ],\n  \"is_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 646,
    "lastModified": "2022-04-07 15:56:00",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1396,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 646,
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
          "id": 278
        },
        "title": "获取中国省份信息列表",
        "path": "aliexpress.logistics.redefining.getallprovince",
        "examples": {
          "data": [
            {
              "output": [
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
                      "paramName": "py_diplay_name",
                      "demo": "an hui sheng",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->py_diplay_name",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948915,
                      "apiId": "150368",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "pyDiplayName",
                      "parentId": 948914,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"pyDiplayName\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "cn_diplay_name",
                      "demo": "安徽省",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->result_list->cn_diplay_name",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948916,
                      "apiId": "150368",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "cnDiplayName",
                      "parentId": 948914,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"cnDiplayName\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "area_id",
                      "demo": "340000",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->result_list->area_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 948917,
                      "apiId": "150368",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "areaId",
                      "parentId": 948914,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"areaId\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 948914,
                  "apiId": "150368",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "result",
                  "parentId": 948913,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.List",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "error_desc",
                  "demo": "System error",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->error_desc",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 948918,
                  "apiId": "150368",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorDesc",
                  "parentId": 948913,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"error description\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "is_success",
                  "demo": "true",
                  "required": false,
                  "paramType": "3",
                  "mappingValue": "result->is_success",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 948919,
                  "apiId": "150368",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "isSuccess",
                  "parentId": 948913,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"is success\"}]"
                }
              ],
              "input": [],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.logistics.redefining.getallprovince\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.logistics.redefining.getallprovince');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.logistics.redefining.getallprovince\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.logistics.redefining.getallprovince')\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.logistics.redefining.getallprovince')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.logistics.redefining.getallprovince' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814444227' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
                  "lang": "CURL"
                }
              ],
              "id": 277,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_logistics_redefining_getallprovince_response\": {\n    \"error_desc\": \"System error\",\n    \"result_list\": [\n      {\n        \"py_diplay_name\": \"an hui sheng\",\n        \"cn_diplay_name\": \"安徽省\",\n        \"area_id\": \"340000\"\n      }\n    ],\n    \"is_success\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"error_desc\": \"System error\",\n  \"result_list\": [\n    {\n      \"py_diplay_name\": \"an hui sheng\",\n      \"cn_diplay_name\": \"安徽省\",\n      \"area_id\": \"340000\"\n    }\n  ],\n  \"is_success\": \"true\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 277
        },
        "endpointParams": {
          "data": [],
          "id": 278
        },
        "lastModified": "2022-04-07 15:56:00",
        "parameters": {
          "data": [],
          "id": null
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1396,
        "desc": "获取中国省份信息列表",
        "outputParameters": {
          "data": [
            {
              "treeId": 948914,
              "data": [],
              "children": [
                {
                  "treeId": 948915,
                  "data": [],
                  "children": [],
                  "name": "py_diplay_name",
                  "id": 785,
                  "type": "String",
                  "required": false,
                  "desc": "pyDiplayName"
                },
                {
                  "treeId": 948916,
                  "data": [],
                  "children": [],
                  "name": "cn_diplay_name",
                  "id": 785,
                  "type": "String",
                  "required": false,
                  "desc": "cnDiplayName"
                },
                {
                  "treeId": 948917,
                  "data": [],
                  "children": [],
                  "name": "area_id",
                  "id": 785,
                  "type": "Number",
                  "required": false,
                  "desc": "areaId"
                }
              ],
              "name": "result_list",
              "id": 785,
              "type": "Object[]",
              "required": false,
              "desc": "result"
            },
            {
              "treeId": 948918,
              "data": [],
              "children": [],
              "name": "error_desc",
              "id": 785,
              "type": "String",
              "required": false,
              "desc": "error description"
            },
            {
              "treeId": 948919,
              "data": [],
              "children": [],
              "name": "is_success",
              "id": 785,
              "type": "Boolean",
              "required": false,
              "desc": "is success"
            }
          ],
          "id": 785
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

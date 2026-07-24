# 图片翻译iframe

- Category: AI Suite (21444)
- Path: `/ai/image/translation/imageData`
- Method: `GET/POST`
- Doc ID: `1559`
- Latest update: 2024-01-24 19:45:18
- View count at download: 827
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21444&path=%2Fai%2Fimage%2Ftranslation%2FimageData&methodType=GET%2FPOST

## Description

根据图片翻译的bizId查询iframe json数据，数据有效期10天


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
| imageEditorId | String | No | 1 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| resCode | Number | No | 服务code参数，200为成功 |
| data | Object | No | 返回结果JSON |
| &nbsp;&nbsp;&nbsp;imageEditorId | String | No | 数据id |
| &nbsp;&nbsp;&nbsp;imageEditor | String | No | 图片数据 |
| requestId | String | No | 请求id |
| resMessage | String | No | 返回状态 |
| success | Boolean | No | 是否成功 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 707 | Expired image or never invoke API. The editor cannot be launched. | 图片过期或未调用图翻API，不支持唤起编辑器。 |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "/ai/image/translation/imageData_response": {
 "data": {
 "imageEditor": "\"\"",
 "imageEditorId": "dc255c7a-b90a-11ee-82fd-00163e0a5adf"
 },
 "requestId": "dc255c7a-b90a-11ee-82fd-00163e0a5adf",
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
 "imageEditor": "\"\"",
 "imageEditorId": "dc255c7a-b90a-11ee-82fd-00163e0a5adf"
 },
 "requestId": "dc255c7a-b90a-11ee-82fd-00163e0a5adf",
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
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resCode",
      "demo": "200",
      "required": false,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4147090,
      "apiId": "303162",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 4147089,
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
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "data",
      "demo": "返回结果JSON",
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
          "paramName": "imageEditorId",
          "demo": "dc255c7a-b90a-11ee-82fd-00163e0a5adf",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4147092,
          "apiId": "303162",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "imageEditorId",
          "parentId": 4147091,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"数据id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "imageEditor",
          "demo": "\"\"",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4147093,
          "apiId": "303162",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "imageEditor",
          "parentId": 4147091,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"图片数据\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4147091,
      "apiId": "303162",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 4147089,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.aidc.service.api.client.image.dto.ImageTransResponse",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回结果JSON\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "requestId",
      "demo": "dc255c7a-b90a-11ee-82fd-00163e0a5adf",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4147094,
      "apiId": "303162",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "requestId",
      "parentId": 4147089,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resMessage",
      "demo": "success",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4147095,
      "apiId": "303162",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "message",
      "parentId": 4147089,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回状态\"}]"
    },
    {
      "serviceParamHttpType": "",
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
      "id": 4147096,
      "apiId": "303162",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4147089,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang,Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否成功\"}]"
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
      "paramName": "imageEditorId",
      "demo": "1",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4147087,
      "apiId": "303162",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "imageEditorId",
      "parentId": 4147086,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"1\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/translation/imageData\");\nrequest.addApiParameter(\"imageEditorId\", \"1\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/translation/imageData');\n$request->addApiParam('imageEditorId','1');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/translation/imageData\");\nrequest.AddApiParameter(\"imageEditorId\", \"1\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/translation/imageData')\nrequest.add_api_parameter(\"imageEditorId\", \"1\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/translation/imageData')\nrequest.add_api_param('imageEditorId', '1')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/ai/image/translation/imageData' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814129506' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'imageEditorId=1' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2178,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/translation/imageData_response\": {\n    \"data\": {\n      \"imageEditor\": \"\\\"\\\"\",\n      \"imageEditorId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\"\n    },\n    \"requestId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"imageEditor\": \"\\\"\\\"\",\n    \"imageEditorId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\"\n  },\n  \"requestId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1559,
    "lastModified": "2024-01-24 19:45:18",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 827,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1559,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Expired image or never invoke API. The editor cannot be launched.",
              "code": "707",
              "data": [],
              "solution": "图片过期或未调用图翻API，不支持唤起编辑器。",
              "id": 2180
            }
          ],
          "id": 2180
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
          "id": 2179
        },
        "title": "图片翻译iframe",
        "path": "/ai/image/translation/imageData",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resCode",
                  "demo": "200",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4147090,
                  "apiId": "303162",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 4147089,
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
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "data",
                  "demo": "返回结果JSON",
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
                      "paramName": "imageEditorId",
                      "demo": "dc255c7a-b90a-11ee-82fd-00163e0a5adf",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4147092,
                      "apiId": "303162",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "imageEditorId",
                      "parentId": 4147091,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"数据id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "imageEditor",
                      "demo": "\"\"",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4147093,
                      "apiId": "303162",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "imageEditor",
                      "parentId": 4147091,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"图片数据\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4147091,
                  "apiId": "303162",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 4147089,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.aidc.service.api.client.image.dto.ImageTransResponse",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回结果JSON\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "requestId",
                  "demo": "dc255c7a-b90a-11ee-82fd-00163e0a5adf",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4147094,
                  "apiId": "303162",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "requestId",
                  "parentId": 4147089,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resMessage",
                  "demo": "success",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4147095,
                  "apiId": "303162",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "message",
                  "parentId": 4147089,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回状态\"}]"
                },
                {
                  "serviceParamHttpType": "",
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
                  "id": 4147096,
                  "apiId": "303162",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4147089,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang,Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否成功\"}]"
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
                  "paramName": "imageEditorId",
                  "demo": "1",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4147087,
                  "apiId": "303162",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "imageEditorId",
                  "parentId": 4147086,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"1\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/translation/imageData\");\nrequest.addApiParameter(\"imageEditorId\", \"1\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/translation/imageData');\n$request->addApiParam('imageEditorId','1');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/translation/imageData\");\nrequest.AddApiParameter(\"imageEditorId\", \"1\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/translation/imageData')\nrequest.add_api_parameter(\"imageEditorId\", \"1\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/translation/imageData')\nrequest.add_api_param('imageEditorId', '1')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/ai/image/translation/imageData' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814129506' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'imageEditorId=1' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2178,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"/ai/image/translation/imageData_response\": {\n    \"data\": {\n      \"imageEditor\": \"\\\"\\\"\",\n      \"imageEditorId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\"\n    },\n    \"requestId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\",\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"success\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"imageEditor\": \"\\\"\\\"\",\n    \"imageEditorId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\"\n  },\n  \"requestId\": \"dc255c7a-b90a-11ee-82fd-00163e0a5adf\",\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2178
        },
        "endpointParams": {
          "data": [],
          "id": 2179
        },
        "lastModified": "2024-01-24 19:45:18",
        "parameters": {
          "data": [
            {
              "treeId": 4147087,
              "data": [],
              "children": [],
              "name": "imageEditorId",
              "id": 2179,
              "type": "String",
              "required": false,
              "desc": "1"
            }
          ],
          "id": 2179
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 827,
        "desc": "根据图片翻译的bizId查询iframe json数据，数据有效期10天",
        "outputParameters": {
          "data": [
            {
              "treeId": 4147090,
              "data": [],
              "children": [],
              "name": "resCode",
              "id": 2181,
              "type": "Number",
              "required": false,
              "desc": "服务code参数，200为成功"
            },
            {
              "treeId": 4147091,
              "data": [],
              "children": [
                {
                  "treeId": 4147092,
                  "data": [],
                  "children": [],
                  "name": "imageEditorId",
                  "id": 2181,
                  "type": "String",
                  "required": false,
                  "desc": "数据id"
                },
                {
                  "treeId": 4147093,
                  "data": [],
                  "children": [],
                  "name": "imageEditor",
                  "id": 2181,
                  "type": "String",
                  "required": false,
                  "desc": "图片数据"
                }
              ],
              "name": "data",
              "id": 2181,
              "type": "Object",
              "required": false,
              "desc": "返回结果JSON"
            },
            {
              "treeId": 4147094,
              "data": [],
              "children": [],
              "name": "requestId",
              "id": 2181,
              "type": "String",
              "required": false,
              "desc": "请求id"
            },
            {
              "treeId": 4147095,
              "data": [],
              "children": [],
              "name": "resMessage",
              "id": 2181,
              "type": "String",
              "required": false,
              "desc": "返回状态"
            },
            {
              "treeId": 4147096,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2181,
              "type": "Boolean",
              "required": false,
              "desc": "是否成功"
            }
          ],
          "id": 2181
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

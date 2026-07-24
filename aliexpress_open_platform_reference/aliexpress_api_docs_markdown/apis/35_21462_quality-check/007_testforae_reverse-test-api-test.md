# testforae

- Category: quality-check (21462)
- Path: `/reverse/test/api/test`
- Method: `hsf`
- Doc ID: `1978`
- Latest update: 2025-09-23 11:21:51
- View count at download: 555
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21462&path=%2Freverse%2Ftest%2Fapi%2Ftest&methodType=hsf

## Description

ces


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
| tulingApiKey | String | Yes | 图灵鉴权key |
| tulingApiSecret | String | Yes | 图灵鉴权secret |
| pointId | Number | Yes | 鉴定点位 |
| imageUrl | String | Yes | 图片链接 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| said | String | No | 图灵单鉴id |
| errMsg | String | No | 错误信息 |
| errCode | Number | No | 错误码 |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "code": "0",
 "errCode": "0",
 "errMsg": "错误",
 "said": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "said",
      "demo": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171059,
      "apiId": "303570",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "said",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵单鉴id"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "errMsg",
      "demo": "错误",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171060,
      "apiId": "303570",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "err_msg",
      "parentId": 0,
      "dataSecurityLevel": "S2",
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
      "paramName": "errCode",
      "demo": "0",
      "required": false,
      "paramType": "2",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171061,
      "apiId": "303570",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "err_code",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "错误码"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "2",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "tulingApiKey",
      "demo": "key",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171055,
      "apiId": "303570",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "Turingsense-Appraisal-Api-Key",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵鉴权key"
    },
    {
      "serviceParamHttpType": "2",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "tulingApiSecret",
      "demo": "serect",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171056,
      "apiId": "303570",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "Turingsense-Appraisal-Api-Secret",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵鉴权secret"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "pointId",
      "demo": "619",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171057,
      "apiId": "303570",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "point_id",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "鉴定点位"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "imageUrl",
      "demo": "https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171058,
      "apiId": "303570",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "image_url",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图片链接"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/reverse/test/api/test\");\nrequest.addApiParameter(\"tulingApiKey\", \"key\");\nrequest.addApiParameter(\"tulingApiSecret\", \"serect\");\nrequest.addApiParameter(\"pointId\", \"619\");\nrequest.addApiParameter(\"imageUrl\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/reverse/test/api/test');\n$request->addApiParam('tulingApiKey','key');\n$request->addApiParam('tulingApiSecret','serect');\n$request->addApiParam('pointId','619');\n$request->addApiParam('imageUrl','https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/reverse/test/api/test\");\nrequest.AddApiParameter(\"tulingApiKey\", \"key\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"serect\");\nrequest.AddApiParameter(\"pointId\", \"619\");\nrequest.AddApiParameter(\"imageUrl\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/reverse/test/api/test')\nrequest.add_api_parameter(\"tulingApiKey\", \"key\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"serect\")\nrequest.add_api_parameter(\"pointId\", \"619\")\nrequest.add_api_parameter(\"imageUrl\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/reverse/test/api/test')\nrequest.add_api_param('tulingApiKey', 'key')\nrequest.add_api_param('tulingApiSecret', 'serect')\nrequest.add_api_param('pointId', '619')\nrequest.add_api_param('imageUrl', 'https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/reverse/test/api/test' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814692276' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tulingApiKey=key' \\\n-d 'tulingApiSecret=serect' \\\n-d 'pointId=619' \\\n-d 'imageUrl=https%3A%2F%2Fae-pic-a1.aliexpress-media.com%2Fkf%2FS0785e3a568e140ed8b34c970c5d63e49U.jpg' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2874,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"错误\",\n  \"said\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1978,
    "lastModified": "2025-09-23 11:21:51",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 555,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1978,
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
          "id": 2875
        },
        "title": "testforae",
        "path": "/reverse/test/api/test",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "said",
                  "demo": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171059,
                  "apiId": "303570",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "said",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵单鉴id"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "errMsg",
                  "demo": "错误",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171060,
                  "apiId": "303570",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "err_msg",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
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
                  "paramName": "errCode",
                  "demo": "0",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171061,
                  "apiId": "303570",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "err_code",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "错误码"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "2",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "tulingApiKey",
                  "demo": "key",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171055,
                  "apiId": "303570",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "Turingsense-Appraisal-Api-Key",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵鉴权key"
                },
                {
                  "serviceParamHttpType": "2",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "tulingApiSecret",
                  "demo": "serect",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171056,
                  "apiId": "303570",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "Turingsense-Appraisal-Api-Secret",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵鉴权secret"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "pointId",
                  "demo": "619",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171057,
                  "apiId": "303570",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "point_id",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "鉴定点位"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "imageUrl",
                  "demo": "https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171058,
                  "apiId": "303570",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "image_url",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图片链接"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/reverse/test/api/test\");\nrequest.addApiParameter(\"tulingApiKey\", \"key\");\nrequest.addApiParameter(\"tulingApiSecret\", \"serect\");\nrequest.addApiParameter(\"pointId\", \"619\");\nrequest.addApiParameter(\"imageUrl\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/reverse/test/api/test');\n$request->addApiParam('tulingApiKey','key');\n$request->addApiParam('tulingApiSecret','serect');\n$request->addApiParam('pointId','619');\n$request->addApiParam('imageUrl','https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/reverse/test/api/test\");\nrequest.AddApiParameter(\"tulingApiKey\", \"key\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"serect\");\nrequest.AddApiParameter(\"pointId\", \"619\");\nrequest.AddApiParameter(\"imageUrl\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/reverse/test/api/test')\nrequest.add_api_parameter(\"tulingApiKey\", \"key\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"serect\")\nrequest.add_api_parameter(\"pointId\", \"619\")\nrequest.add_api_parameter(\"imageUrl\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/reverse/test/api/test')\nrequest.add_api_param('tulingApiKey', 'key')\nrequest.add_api_param('tulingApiSecret', 'serect')\nrequest.add_api_param('pointId', '619')\nrequest.add_api_param('imageUrl', 'https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/reverse/test/api/test' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814692276' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tulingApiKey=key' \\\n-d 'tulingApiSecret=serect' \\\n-d 'pointId=619' \\\n-d 'imageUrl=https%3A%2F%2Fae-pic-a1.aliexpress-media.com%2Fkf%2FS0785e3a568e140ed8b34c970c5d63e49U.jpg' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2874,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"错误\",\n  \"said\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2874
        },
        "endpointParams": {
          "data": [],
          "id": 2875
        },
        "lastModified": "2025-09-23 11:21:51",
        "parameters": {
          "data": [
            {
              "treeId": 4171055,
              "data": [],
              "children": [],
              "name": "tulingApiKey",
              "id": 2875,
              "type": "String",
              "required": true,
              "desc": "图灵鉴权key"
            },
            {
              "treeId": 4171056,
              "data": [],
              "children": [],
              "name": "tulingApiSecret",
              "id": 2875,
              "type": "String",
              "required": true,
              "desc": "图灵鉴权secret"
            },
            {
              "treeId": 4171057,
              "data": [],
              "children": [],
              "name": "pointId",
              "id": 2875,
              "type": "Number",
              "required": true,
              "desc": "鉴定点位"
            },
            {
              "treeId": 4171058,
              "data": [],
              "children": [],
              "name": "imageUrl",
              "id": 2875,
              "type": "String",
              "required": true,
              "desc": "图片链接"
            }
          ],
          "id": 2875
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 555,
        "desc": "ces ",
        "outputParameters": {
          "data": [
            {
              "treeId": 4171059,
              "data": [],
              "children": [],
              "name": "said",
              "id": 2877,
              "type": "String",
              "required": false,
              "desc": "图灵单鉴id"
            },
            {
              "treeId": 4171060,
              "data": [],
              "children": [],
              "name": "errMsg",
              "id": 2877,
              "type": "String",
              "required": false,
              "desc": "错误信息"
            },
            {
              "treeId": 4171061,
              "data": [],
              "children": [],
              "name": "errCode",
              "id": 2877,
              "type": "Number",
              "required": false,
              "desc": "错误码"
            }
          ],
          "id": 2877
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

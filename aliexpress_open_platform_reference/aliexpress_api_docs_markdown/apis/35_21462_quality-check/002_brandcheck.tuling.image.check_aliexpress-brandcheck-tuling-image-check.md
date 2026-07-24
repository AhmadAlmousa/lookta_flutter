# brandcheck.tuling.image.check

- Category: quality-check (21462)
- Path: `/aliexpress/brandcheck/tuling/image/check`
- Method: `hsf`
- Doc ID: `1980`
- Latest update: 2025-09-30 09:46:41
- View count at download: 563
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21462&path=%2Faliexpress%2Fbrandcheck%2Ftuling%2Fimage%2Fcheck&methodType=hsf

## Description

brandcheck.tuling.image.check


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
| imageUrl | String | Yes | 图片链接 |
| tulingApiKey | String | Yes | 图灵apiKey |
| tulingApiSecret | String | Yes | 图灵apiSecret |
| pointId | Number | Yes | 鉴定点位id |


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
 "errMsg": "error",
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
      "id": 4171265,
      "apiId": "303575",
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
      "demo": "error",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171266,
      "apiId": "303575",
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
      "id": 4171267,
      "apiId": "303575",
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
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "imageUrl",
      "demo": "https://oss.turingsenseai.com/1585717977483177.png",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171264,
      "apiId": "303575",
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
    },
    {
      "serviceParamHttpType": "2",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "tulingApiKey",
      "demo": "f156d04e81fcbf80ce80bf1e50e029a5",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171261,
      "apiId": "303575",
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
      "desc": "图灵apiKey"
    },
    {
      "serviceParamHttpType": "2",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "tulingApiSecret",
      "demo": "496c0a70fcc140184f66e3eeb8ac74c5",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171262,
      "apiId": "303575",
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
      "desc": "图灵apiSecret"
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
      "id": 4171263,
      "apiId": "303575",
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
      "desc": "鉴定点位id"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/brandcheck/tuling/image/check\");\nrequest.addApiParameter(\"imageUrl\", \"https://oss.turingsenseai.com/1585717977483177.png\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.addApiParameter(\"pointId\", \"619\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/brandcheck/tuling/image/check');\n$request->addApiParam('imageUrl','https://oss.turingsenseai.com/1585717977483177.png');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\n$request->addApiParam('pointId','619');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/brandcheck/tuling/image/check\");\nrequest.AddApiParameter(\"imageUrl\", \"https://oss.turingsenseai.com/1585717977483177.png\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.AddApiParameter(\"pointId\", \"619\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/brandcheck/tuling/image/check')\nrequest.add_api_parameter(\"imageUrl\", \"https://oss.turingsenseai.com/1585717977483177.png\")\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nrequest.add_api_parameter(\"pointId\", \"619\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/brandcheck/tuling/image/check')\nrequest.add_api_param('imageUrl', 'https://oss.turingsenseai.com/1585717977483177.png')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nrequest.add_api_param('pointId', '619')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/aliexpress/brandcheck/tuling/image/check' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814687102' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'imageUrl=https%3A%2F%2Foss.turingsenseai.com%2F1585717977483177.png' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n-d 'pointId=619' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2878,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"error\",\n  \"said\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1980,
    "lastModified": "2025-09-30 09:46:41",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 563,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1980,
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
          "id": 2879
        },
        "title": "brandcheck.tuling.image.check",
        "path": "/aliexpress/brandcheck/tuling/image/check",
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
                  "id": 4171265,
                  "apiId": "303575",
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
                  "demo": "error",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171266,
                  "apiId": "303575",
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
                  "id": 4171267,
                  "apiId": "303575",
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
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "imageUrl",
                  "demo": "https://oss.turingsenseai.com/1585717977483177.png",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171264,
                  "apiId": "303575",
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
                },
                {
                  "serviceParamHttpType": "2",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "tulingApiKey",
                  "demo": "f156d04e81fcbf80ce80bf1e50e029a5",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171261,
                  "apiId": "303575",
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
                  "desc": "图灵apiKey"
                },
                {
                  "serviceParamHttpType": "2",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "tulingApiSecret",
                  "demo": "496c0a70fcc140184f66e3eeb8ac74c5",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171262,
                  "apiId": "303575",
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
                  "desc": "图灵apiSecret"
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
                  "id": 4171263,
                  "apiId": "303575",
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
                  "desc": "鉴定点位id"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/brandcheck/tuling/image/check\");\nrequest.addApiParameter(\"imageUrl\", \"https://oss.turingsenseai.com/1585717977483177.png\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.addApiParameter(\"pointId\", \"619\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/brandcheck/tuling/image/check');\n$request->addApiParam('imageUrl','https://oss.turingsenseai.com/1585717977483177.png');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\n$request->addApiParam('pointId','619');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/brandcheck/tuling/image/check\");\nrequest.AddApiParameter(\"imageUrl\", \"https://oss.turingsenseai.com/1585717977483177.png\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.AddApiParameter(\"pointId\", \"619\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/brandcheck/tuling/image/check')\nrequest.add_api_parameter(\"imageUrl\", \"https://oss.turingsenseai.com/1585717977483177.png\")\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nrequest.add_api_parameter(\"pointId\", \"619\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/brandcheck/tuling/image/check')\nrequest.add_api_param('imageUrl', 'https://oss.turingsenseai.com/1585717977483177.png')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nrequest.add_api_param('pointId', '619')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/aliexpress/brandcheck/tuling/image/check' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814687102' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'imageUrl=https%3A%2F%2Foss.turingsenseai.com%2F1585717977483177.png' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n-d 'pointId=619' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2878,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"error\",\n  \"said\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2878
        },
        "endpointParams": {
          "data": [],
          "id": 2879
        },
        "lastModified": "2025-09-30 09:46:41",
        "parameters": {
          "data": [
            {
              "treeId": 4171264,
              "data": [],
              "children": [],
              "name": "imageUrl",
              "id": 2879,
              "type": "String",
              "required": true,
              "desc": "图片链接"
            },
            {
              "treeId": 4171261,
              "data": [],
              "children": [],
              "name": "tulingApiKey",
              "id": 2879,
              "type": "String",
              "required": true,
              "desc": "图灵apiKey"
            },
            {
              "treeId": 4171262,
              "data": [],
              "children": [],
              "name": "tulingApiSecret",
              "id": 2879,
              "type": "String",
              "required": true,
              "desc": "图灵apiSecret"
            },
            {
              "treeId": 4171263,
              "data": [],
              "children": [],
              "name": "pointId",
              "id": 2879,
              "type": "Number",
              "required": true,
              "desc": "鉴定点位id"
            }
          ],
          "id": 2879
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 563,
        "desc": "brandcheck.tuling.image.check",
        "outputParameters": {
          "data": [
            {
              "treeId": 4171265,
              "data": [],
              "children": [],
              "name": "said",
              "id": 2881,
              "type": "String",
              "required": false,
              "desc": "图灵单鉴id"
            },
            {
              "treeId": 4171266,
              "data": [],
              "children": [],
              "name": "errMsg",
              "id": 2881,
              "type": "String",
              "required": false,
              "desc": "错误信息"
            },
            {
              "treeId": 4171267,
              "data": [],
              "children": [],
              "name": "errCode",
              "id": 2881,
              "type": "Number",
              "required": false,
              "desc": "错误码"
            }
          ],
          "id": 2881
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

# test.tuling.packagecheck

- Category: quality-check (21462)
- Path: `/test/tuling/packagecheck`
- Method: `hsf`
- Doc ID: `1984`
- Latest update: 2025-10-09 14:03:05
- View count at download: 556
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21462&path=%2Ftest%2Ftuling%2Fpackagecheck&methodType=hsf

## Description

test.tuling.packagecheck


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
| points | String[] | Yes | 图灵单鉴id列表 |
| sheetId | String | Yes | 质检单id |
| code | String | Yes | 图灵侧代码 |
| tulingApiKey | String | Yes | 图灵serectKey |
| tulingApiSecret | String | Yes | 图灵serecctValue |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| errCode | Number | No | 错误码 |
| errMsg | String | No | 错误信息 |
| oaid | String | No | 图灵整鉴id |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "code": "0",
 "errCode": "0",
 "errMsg": "something\u0001wrong",
 "request_id": "0ba2887315178178017221014",
 "oaid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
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
      "id": 4171067,
      "apiId": "303571",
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
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "errMsg",
      "demo": "something\u0001wrong",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171068,
      "apiId": "303571",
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
      "paramName": "oaid",
      "demo": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171069,
      "apiId": "303571",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "oaid",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵整鉴id"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "3",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "points",
      "demo": "[\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\",\u0001\"xxx\"]\u0001",
      "required": true,
      "paramType": "String[]",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171062,
      "apiId": "303571",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "points",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵单鉴id列表"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "sheetId",
      "demo": "ZJ1234",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171063,
      "apiId": "303571",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "sheet_id",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "质检单id"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "code",
      "demo": "801750000",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171064,
      "apiId": "303571",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵侧代码"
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
      "id": 4171065,
      "apiId": "303571",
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
      "desc": "图灵serectKey"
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
      "id": 4171066,
      "apiId": "303571",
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
      "desc": "图灵serecctValue"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/test/tuling/packagecheck\");\nrequest.addApiParameter(\"points\", \"[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001\");\nrequest.addApiParameter(\"sheetId\", \"ZJ1234\");\nrequest.addApiParameter(\"code\", \"801750000\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/test/tuling/packagecheck');\n$request->addApiParam('points','[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001');\n$request->addApiParam('sheetId','ZJ1234');\n$request->addApiParam('code','801750000');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/test/tuling/packagecheck\");\nrequest.AddApiParameter(\"points\", \"[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001\");\nrequest.AddApiParameter(\"sheetId\", \"ZJ1234\");\nrequest.AddApiParameter(\"code\", \"801750000\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/test/tuling/packagecheck')\nrequest.add_api_parameter(\"points\", \"[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001\")\nrequest.add_api_parameter(\"sheetId\", \"ZJ1234\")\nrequest.add_api_parameter(\"code\", \"801750000\")\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/test/tuling/packagecheck')\nrequest.add_api_param('points', '[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001')\nrequest.add_api_param('sheetId', 'ZJ1234')\nrequest.add_api_param('code', '801750000')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/test/tuling/packagecheck' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814691444' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'points=%5B%22a1b2c3d4-e5f6-7890-abcd-ef1234567890%22%2C%01%22xxx%22%5D%01' \\\n-d 'sheetId=ZJ1234' \\\n-d 'code=801750000' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2894,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"something\\u0001wrong\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"oaid\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\"\n}"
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
    "id": 1984,
    "lastModified": "2025-10-09 14:03:05",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 556,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1984,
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
          "id": 2895
        },
        "title": "test.tuling.packagecheck",
        "path": "/test/tuling/packagecheck",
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
                  "id": 4171067,
                  "apiId": "303571",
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
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "errMsg",
                  "demo": "something\u0001wrong",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171068,
                  "apiId": "303571",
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
                  "paramName": "oaid",
                  "demo": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171069,
                  "apiId": "303571",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "oaid",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵整鉴id"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "3",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "points",
                  "demo": "[\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\",\u0001\"xxx\"]\u0001",
                  "required": true,
                  "paramType": "String[]",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171062,
                  "apiId": "303571",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "points",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵单鉴id列表"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "sheetId",
                  "demo": "ZJ1234",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171063,
                  "apiId": "303571",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "sheet_id",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "质检单id"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "code",
                  "demo": "801750000",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171064,
                  "apiId": "303571",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵侧代码"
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
                  "id": 4171065,
                  "apiId": "303571",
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
                  "desc": "图灵serectKey"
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
                  "id": 4171066,
                  "apiId": "303571",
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
                  "desc": "图灵serecctValue"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/test/tuling/packagecheck\");\nrequest.addApiParameter(\"points\", \"[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001\");\nrequest.addApiParameter(\"sheetId\", \"ZJ1234\");\nrequest.addApiParameter(\"code\", \"801750000\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/test/tuling/packagecheck');\n$request->addApiParam('points','[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001');\n$request->addApiParam('sheetId','ZJ1234');\n$request->addApiParam('code','801750000');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/test/tuling/packagecheck\");\nrequest.AddApiParameter(\"points\", \"[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001\");\nrequest.AddApiParameter(\"sheetId\", \"ZJ1234\");\nrequest.AddApiParameter(\"code\", \"801750000\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/test/tuling/packagecheck')\nrequest.add_api_parameter(\"points\", \"[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001\")\nrequest.add_api_parameter(\"sheetId\", \"ZJ1234\")\nrequest.add_api_parameter(\"code\", \"801750000\")\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/test/tuling/packagecheck')\nrequest.add_api_param('points', '[\\\"a1b2c3d4-e5f6-7890-abcd-ef1234567890\\\",\\u0001\\\"xxx\\\"]\\u0001')\nrequest.add_api_param('sheetId', 'ZJ1234')\nrequest.add_api_param('code', '801750000')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/test/tuling/packagecheck' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814691444' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'points=%5B%22a1b2c3d4-e5f6-7890-abcd-ef1234567890%22%2C%01%22xxx%22%5D%01' \\\n-d 'sheetId=ZJ1234' \\\n-d 'code=801750000' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2894,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"something\\u0001wrong\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"oaid\": \"a1b2c3d4-e5f6-7890-abcd-ef1234567890\"\n}"
            }
          ],
          "id": 2894
        },
        "endpointParams": {
          "data": [],
          "id": 2895
        },
        "lastModified": "2025-10-09 14:03:05",
        "parameters": {
          "data": [
            {
              "treeId": 4171062,
              "data": [],
              "children": [],
              "name": "points",
              "id": 2895,
              "type": "String[]",
              "required": true,
              "desc": "图灵单鉴id列表"
            },
            {
              "treeId": 4171063,
              "data": [],
              "children": [],
              "name": "sheetId",
              "id": 2895,
              "type": "String",
              "required": true,
              "desc": "质检单id"
            },
            {
              "treeId": 4171064,
              "data": [],
              "children": [],
              "name": "code",
              "id": 2895,
              "type": "String",
              "required": true,
              "desc": "图灵侧代码"
            },
            {
              "treeId": 4171065,
              "data": [],
              "children": [],
              "name": "tulingApiKey",
              "id": 2895,
              "type": "String",
              "required": true,
              "desc": "图灵serectKey"
            },
            {
              "treeId": 4171066,
              "data": [],
              "children": [],
              "name": "tulingApiSecret",
              "id": 2895,
              "type": "String",
              "required": true,
              "desc": "图灵serecctValue"
            }
          ],
          "id": 2895
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 556,
        "desc": "test.tuling.packagecheck",
        "outputParameters": {
          "data": [
            {
              "treeId": 4171067,
              "data": [],
              "children": [],
              "name": "errCode",
              "id": 2897,
              "type": "Number",
              "required": false,
              "desc": "错误码"
            },
            {
              "treeId": 4171068,
              "data": [],
              "children": [],
              "name": "errMsg",
              "id": 2897,
              "type": "String",
              "required": false,
              "desc": "错误信息"
            },
            {
              "treeId": 4171069,
              "data": [],
              "children": [],
              "name": "oaid",
              "id": 2897,
              "type": "String",
              "required": false,
              "desc": "图灵整鉴id"
            }
          ],
          "id": 2897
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

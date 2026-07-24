# brandcheck.tuling.image.add

- Category: quality-check (21462)
- Path: `/aliexpress/brandcheck/tuling/image/add`
- Method: `hsf`
- Doc ID: `1987`
- Latest update: 2025-10-15 15:00:46
- View count at download: 573
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21462&path=%2Faliexpress%2Fbrandcheck%2Ftuling%2Fimage%2Fadd&methodType=hsf

## Description

brandcheck.tuling.image.add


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
| tulingApiKey | String | Yes | 图灵apikey |
| tulingApiSecret | String | Yes | 图灵apisecret |
| oaid | String | Yes | 图灵整鉴id |
| sheetId | String | Yes | 质检单id |
| code | String | Yes | 图灵鉴定绑定码 |
| points | String[] | Yes | 鉴定点said列表 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| errCode | Number | No | 错误码 |
| errMsg | String | No | 错误信息 |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "code": "0",
 "errCode": "0",
 "errMsg": "error",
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
      "id": 4171351,
      "apiId": "303579",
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
      "demo": "error",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171352,
      "apiId": "303579",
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
      "demo": "f156d04e81fcbf80ce80bf1e50e029a5",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171345,
      "apiId": "303579",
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
      "desc": "图灵apikey"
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
      "id": 4171346,
      "apiId": "303579",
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
      "desc": "图灵apisecret"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "oaid",
      "demo": "AI24Q9FQ",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171347,
      "apiId": "303579",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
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
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "sheetId",
      "demo": "ZJ12313131",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171348,
      "apiId": "303579",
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
      "demo": "8908913",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171349,
      "apiId": "303579",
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
      "desc": "图灵鉴定绑定码"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "3",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "points",
      "demo": "[\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\"]",
      "required": true,
      "paramType": "String[]",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171350,
      "apiId": "303579",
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
      "desc": "鉴定点said列表"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/brandcheck/tuling/image/add\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.addApiParameter(\"oaid\", \"AI24Q9FQ\");\nrequest.addApiParameter(\"sheetId\", \"ZJ12313131\");\nrequest.addApiParameter(\"code\", \"8908913\");\nrequest.addApiParameter(\"points\", \"[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/brandcheck/tuling/image/add');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\n$request->addApiParam('oaid','AI24Q9FQ');\n$request->addApiParam('sheetId','ZJ12313131');\n$request->addApiParam('code','8908913');\n$request->addApiParam('points','[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/brandcheck/tuling/image/add\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.AddApiParameter(\"oaid\", \"AI24Q9FQ\");\nrequest.AddApiParameter(\"sheetId\", \"ZJ12313131\");\nrequest.AddApiParameter(\"code\", \"8908913\");\nrequest.AddApiParameter(\"points\", \"[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/brandcheck/tuling/image/add')\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nrequest.add_api_parameter(\"oaid\", \"AI24Q9FQ\")\nrequest.add_api_parameter(\"sheetId\", \"ZJ12313131\")\nrequest.add_api_parameter(\"code\", \"8908913\")\nrequest.add_api_parameter(\"points\", \"[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/brandcheck/tuling/image/add')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nrequest.add_api_param('oaid', 'AI24Q9FQ')\nrequest.add_api_param('sheetId', 'ZJ12313131')\nrequest.add_api_param('code', '8908913')\nrequest.add_api_param('points', '[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/aliexpress/brandcheck/tuling/image/add' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814686298' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n-d 'oaid=AI24Q9FQ' \\\n-d 'sheetId=ZJ12313131' \\\n-d 'code=8908913' \\\n-d 'points=%5B%2222eb0eac-d485-43a4-9f83-b6f1078c94ff%22%5D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2902,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"error\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1987,
    "lastModified": "2025-10-15 15:00:46",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 573,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1987,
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
          "id": 2903
        },
        "title": "brandcheck.tuling.image.add",
        "path": "/aliexpress/brandcheck/tuling/image/add",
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
                  "id": 4171351,
                  "apiId": "303579",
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
                  "demo": "error",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171352,
                  "apiId": "303579",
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
                  "demo": "f156d04e81fcbf80ce80bf1e50e029a5",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171345,
                  "apiId": "303579",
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
                  "desc": "图灵apikey"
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
                  "id": 4171346,
                  "apiId": "303579",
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
                  "desc": "图灵apisecret"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "oaid",
                  "demo": "AI24Q9FQ",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171347,
                  "apiId": "303579",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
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
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "sheetId",
                  "demo": "ZJ12313131",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171348,
                  "apiId": "303579",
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
                  "demo": "8908913",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171349,
                  "apiId": "303579",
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
                  "desc": "图灵鉴定绑定码"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "3",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "points",
                  "demo": "[\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\"]",
                  "required": true,
                  "paramType": "String[]",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171350,
                  "apiId": "303579",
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
                  "desc": "鉴定点said列表"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/brandcheck/tuling/image/add\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.addApiParameter(\"oaid\", \"AI24Q9FQ\");\nrequest.addApiParameter(\"sheetId\", \"ZJ12313131\");\nrequest.addApiParameter(\"code\", \"8908913\");\nrequest.addApiParameter(\"points\", \"[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/brandcheck/tuling/image/add');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\n$request->addApiParam('oaid','AI24Q9FQ');\n$request->addApiParam('sheetId','ZJ12313131');\n$request->addApiParam('code','8908913');\n$request->addApiParam('points','[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/brandcheck/tuling/image/add\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.AddApiParameter(\"oaid\", \"AI24Q9FQ\");\nrequest.AddApiParameter(\"sheetId\", \"ZJ12313131\");\nrequest.AddApiParameter(\"code\", \"8908913\");\nrequest.AddApiParameter(\"points\", \"[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/brandcheck/tuling/image/add')\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nrequest.add_api_parameter(\"oaid\", \"AI24Q9FQ\")\nrequest.add_api_parameter(\"sheetId\", \"ZJ12313131\")\nrequest.add_api_parameter(\"code\", \"8908913\")\nrequest.add_api_parameter(\"points\", \"[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/brandcheck/tuling/image/add')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nrequest.add_api_param('oaid', 'AI24Q9FQ')\nrequest.add_api_param('sheetId', 'ZJ12313131')\nrequest.add_api_param('code', '8908913')\nrequest.add_api_param('points', '[\\\"22eb0eac-d485-43a4-9f83-b6f1078c94ff\\\"]')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/aliexpress/brandcheck/tuling/image/add' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814686298' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n-d 'oaid=AI24Q9FQ' \\\n-d 'sheetId=ZJ12313131' \\\n-d 'code=8908913' \\\n-d 'points=%5B%2222eb0eac-d485-43a4-9f83-b6f1078c94ff%22%5D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2902,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"error\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2902
        },
        "endpointParams": {
          "data": [],
          "id": 2903
        },
        "lastModified": "2025-10-15 15:00:46",
        "parameters": {
          "data": [
            {
              "treeId": 4171345,
              "data": [],
              "children": [],
              "name": "tulingApiKey",
              "id": 2903,
              "type": "String",
              "required": true,
              "desc": "图灵apikey"
            },
            {
              "treeId": 4171346,
              "data": [],
              "children": [],
              "name": "tulingApiSecret",
              "id": 2903,
              "type": "String",
              "required": true,
              "desc": "图灵apisecret"
            },
            {
              "treeId": 4171347,
              "data": [],
              "children": [],
              "name": "oaid",
              "id": 2903,
              "type": "String",
              "required": true,
              "desc": "图灵整鉴id"
            },
            {
              "treeId": 4171348,
              "data": [],
              "children": [],
              "name": "sheetId",
              "id": 2903,
              "type": "String",
              "required": true,
              "desc": "质检单id"
            },
            {
              "treeId": 4171349,
              "data": [],
              "children": [],
              "name": "code",
              "id": 2903,
              "type": "String",
              "required": true,
              "desc": "图灵鉴定绑定码"
            },
            {
              "treeId": 4171350,
              "data": [],
              "children": [],
              "name": "points",
              "id": 2903,
              "type": "String[]",
              "required": true,
              "desc": "鉴定点said列表"
            }
          ],
          "id": 2903
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 573,
        "desc": "brandcheck.tuling.image.add",
        "outputParameters": {
          "data": [
            {
              "treeId": 4171351,
              "data": [],
              "children": [],
              "name": "errCode",
              "id": 2905,
              "type": "Number",
              "required": false,
              "desc": "错误码"
            },
            {
              "treeId": 4171352,
              "data": [],
              "children": [],
              "name": "errMsg",
              "id": 2905,
              "type": "String",
              "required": false,
              "desc": "错误信息"
            }
          ],
          "id": 2905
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

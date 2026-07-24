# 查询商家店铺诊断问题列表

- Category: AE-Seller (20895)
- Path: `aliexpress.merchant.diagnosis.query`
- Method: `GET/POST`
- Doc ID: `1320`
- Latest update: 2023-07-14 16:33:44
- View count at download: 1483
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20895&path=aliexpress.merchant.diagnosis.query&methodType=GET%2FPOST

## Description

提供商家体检状态及预警信息。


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

_None documented._


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| response | Object | Yes | 结果 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 调用结果 |
| &nbsp;&nbsp;&nbsp;error_message | String | Yes | 错误信息 |
| &nbsp;&nbsp;&nbsp;diagnosisResult | Object | Yes | 体检结果 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;level | Object | Yes | 体检等级 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;levelCode | Number | Yes | 体检等级。0：健康；100：一般；200：严重；300：店铺冻结；400：关店 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;name | String | Yes | 体检等级名称 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;issue_num | Number | Yes | 问题数量 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;action_url | String | Yes | 处理链接 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;shop_status_desc | String | Yes | 店铺体检状态 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误码 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| ISP ERROR | The account which gives the authorization doesn't exist. Please check the authorization account. | Check whether this account is available |


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_merchant_diagnosis_query_response": {
 "response": {
 "error_message": "system error",
 "success": "true",
 "error_code": "401",
 "diagnosisResult": {
 "action_url": "https://csp.aliexpress.com/",
 "level": {
 "levelCode": "100",
 "name": "严重"
 },
 "issue_num": "3",
 "shop_status_desc": "健康"
 }
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "response": {
 "error_message": "system error",
 "success": "true",
 "error_code": "401",
 "diagnosisResult": {
 "action_url": "https://csp.aliexpress.com/",
 "level": {
 "levelCode": "100",
 "name": "严重"
 },
 "issue_num": "3",
 "shop_status_desc": "健康"
 }
 },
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
      "paramName": "response",
      "demo": "{}",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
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
          "paramName": "success",
          "demo": "true",
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4046603,
          "apiId": "300990",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4046602,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"调用结果\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_message",
          "demo": "system error",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4046604,
          "apiId": "300990",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4046602,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "diagnosisResult",
          "demo": "{}",
          "required": true,
          "paramType": "4",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [
            {
              "serviceParamHttpType": "",
              "serviceParamType": "2",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "level",
              "demo": "{}",
              "required": true,
              "paramType": "4",
              "mappingValue": "",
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
                  "paramName": "levelCode",
                  "demo": "100",
                  "required": true,
                  "paramType": "2",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4046607,
                  "apiId": "300990",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "level",
                  "parentId": 4046606,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"体检等级。0：健康；100：一般；200：严重；300：店铺冻结；400：关店\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "name",
                  "demo": "严重",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4046608,
                  "apiId": "300990",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "name",
                  "parentId": 4046606,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"体检等级名称\"}]"
                }
              ],
              "maxListSize": "",
              "id": 4046606,
              "apiId": "300990",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "level",
              "parentId": 4046605,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "com.aliexpress.eu.merchant.center.app.merchant.diagnosis.service.dto.IsvMerchantHealthLevel",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"体检等级\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "issue_num",
              "demo": "3",
              "required": true,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4046609,
              "apiId": "300990",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "issueNum",
              "parentId": 4046605,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.Integer",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"问题数量\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "action_url",
              "demo": "https://csp.aliexpress.com/",
              "required": true,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4046610,
              "apiId": "300990",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "actionUrl",
              "parentId": 4046605,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"处理链接\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "shop_status_desc",
              "demo": "健康",
              "required": true,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4046611,
              "apiId": "300990",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "shopStatusDesc",
              "parentId": 4046605,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"店铺体检状态\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4046605,
          "apiId": "300990",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "resultDTO",
          "parentId": 4046602,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "com.aliexpress.eu.merchant.center.app.merchant.diagnosis.service.dto.IsvMerchantDiagnosisResultDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"体检结果\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "401",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4046612,
          "apiId": "300990",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4046602,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4046602,
      "apiId": "300990",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.aliexpress.eu.merchant.center.app.merchant.diagnosis.service.dto.GetIsvDiagnosisResponseDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"结果\"}]"
    }
  ],
  "input": [],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.diagnosis.query\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.diagnosis.query');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.diagnosis.query\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.diagnosis.query')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.diagnosis.query')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.merchant.diagnosis.query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814481905' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
      "lang": "CURL"
    }
  ],
  "id": 1824,
  "complexResponseCode": "{\n  \"aliexpress_merchant_diagnosis_query_response\": {\n    \"response\": {\n      \"error_message\": \"system error\",\n      \"success\": \"true\",\n      \"error_code\": \"401\",\n      \"diagnosisResult\": {\n        \"action_url\": \"https://csp.aliexpress.com/\",\n        \"level\": {\n          \"levelCode\": \"100\",\n          \"name\": \"严重\"\n        },\n        \"issue_num\": \"3\",\n        \"shop_status_desc\": \"健康\"\n      }\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"response\": {\n    \"error_message\": \"system error\",\n    \"success\": \"true\",\n    \"error_code\": \"401\",\n    \"diagnosisResult\": {\n      \"action_url\": \"https://csp.aliexpress.com/\",\n      \"level\": {\n        \"levelCode\": \"100\",\n        \"name\": \"严重\"\n      },\n      \"issue_num\": \"3\",\n      \"shop_status_desc\": \"健康\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1320,
    "lastModified": "2023-07-14 16:33:44",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1483,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1320,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "The account which gives the authorization doesn't exist. Please check the authorization account.",
              "code": "ISP ERROR",
              "data": [],
              "solution": "Check whether this account is available",
              "id": 1826
            }
          ],
          "id": 1826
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
          "id": 1825
        },
        "title": "查询商家店铺诊断问题列表",
        "path": "aliexpress.merchant.diagnosis.query",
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
                  "paramName": "response",
                  "demo": "{}",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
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
                      "paramName": "success",
                      "demo": "true",
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4046603,
                      "apiId": "300990",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4046602,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"调用结果\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_message",
                      "demo": "system error",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4046604,
                      "apiId": "300990",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4046602,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "diagnosisResult",
                      "demo": "{}",
                      "required": true,
                      "paramType": "4",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "2",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "level",
                          "demo": "{}",
                          "required": true,
                          "paramType": "4",
                          "mappingValue": "",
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
                              "paramName": "levelCode",
                              "demo": "100",
                              "required": true,
                              "paramType": "2",
                              "mappingValue": "",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4046607,
                              "apiId": "300990",
                              "docVisible": true,
                              "paramOrder": "",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "level",
                              "parentId": 4046606,
                              "dataSecurityLevel": "C2",
                              "serviceParamPath": "java.lang.Integer",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"体检等级。0：健康；100：一般；200：严重；300：店铺冻结；400：关店\"}]"
                            },
                            {
                              "serviceParamHttpType": "",
                              "serviceParamType": "1",
                              "hitLog": null,
                              "defaultValue": "",
                              "previewDemo": "",
                              "maxSize": "",
                              "paramName": "name",
                              "demo": "严重",
                              "required": true,
                              "paramType": "1",
                              "mappingValue": "",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4046608,
                              "apiId": "300990",
                              "docVisible": true,
                              "paramOrder": "",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "name",
                              "parentId": 4046606,
                              "dataSecurityLevel": "C2",
                              "serviceParamPath": "java.lang.String",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"体检等级名称\"}]"
                            }
                          ],
                          "maxListSize": "",
                          "id": 4046606,
                          "apiId": "300990",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "level",
                          "parentId": 4046605,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "com.aliexpress.eu.merchant.center.app.merchant.diagnosis.service.dto.IsvMerchantHealthLevel",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"体检等级\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "issue_num",
                          "demo": "3",
                          "required": true,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4046609,
                          "apiId": "300990",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "issueNum",
                          "parentId": 4046605,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.Integer",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"问题数量\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "action_url",
                          "demo": "https://csp.aliexpress.com/",
                          "required": true,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4046610,
                          "apiId": "300990",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "actionUrl",
                          "parentId": 4046605,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"处理链接\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "shop_status_desc",
                          "demo": "健康",
                          "required": true,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4046611,
                          "apiId": "300990",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "shopStatusDesc",
                          "parentId": 4046605,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"店铺体检状态\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4046605,
                      "apiId": "300990",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "resultDTO",
                      "parentId": 4046602,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "com.aliexpress.eu.merchant.center.app.merchant.diagnosis.service.dto.IsvMerchantDiagnosisResultDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"体检结果\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "401",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4046612,
                      "apiId": "300990",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4046602,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4046602,
                  "apiId": "300990",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.aliexpress.eu.merchant.center.app.merchant.diagnosis.service.dto.GetIsvDiagnosisResponseDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"结果\"}]"
                }
              ],
              "input": [],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.diagnosis.query\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.diagnosis.query');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.diagnosis.query\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.diagnosis.query')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.diagnosis.query')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.merchant.diagnosis.query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814481905' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
                  "lang": "CURL"
                }
              ],
              "id": 1824,
              "complexResponseCode": "{\n  \"aliexpress_merchant_diagnosis_query_response\": {\n    \"response\": {\n      \"error_message\": \"system error\",\n      \"success\": \"true\",\n      \"error_code\": \"401\",\n      \"diagnosisResult\": {\n        \"action_url\": \"https://csp.aliexpress.com/\",\n        \"level\": {\n          \"levelCode\": \"100\",\n          \"name\": \"严重\"\n        },\n        \"issue_num\": \"3\",\n        \"shop_status_desc\": \"健康\"\n      }\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"response\": {\n    \"error_message\": \"system error\",\n    \"success\": \"true\",\n    \"error_code\": \"401\",\n    \"diagnosisResult\": {\n      \"action_url\": \"https://csp.aliexpress.com/\",\n      \"level\": {\n        \"levelCode\": \"100\",\n        \"name\": \"严重\"\n      },\n      \"issue_num\": \"3\",\n      \"shop_status_desc\": \"健康\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1824
        },
        "endpointParams": {
          "data": [],
          "id": 1825
        },
        "lastModified": "2023-07-14 16:33:44",
        "parameters": {
          "data": [],
          "id": null
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1483,
        "desc": "提供商家体检状态及预警信息。",
        "outputParameters": {
          "data": [
            {
              "treeId": 4046602,
              "data": [],
              "children": [
                {
                  "treeId": 4046603,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1827,
                  "type": "Boolean",
                  "required": true,
                  "desc": "调用结果"
                },
                {
                  "treeId": 4046604,
                  "data": [],
                  "children": [],
                  "name": "error_message",
                  "id": 1827,
                  "type": "String",
                  "required": true,
                  "desc": "错误信息"
                },
                {
                  "treeId": 4046605,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4046606,
                      "data": [],
                      "children": [
                        {
                          "treeId": 4046607,
                          "data": [],
                          "children": [],
                          "name": "levelCode",
                          "id": 1827,
                          "type": "Number",
                          "required": true,
                          "desc": "体检等级。0：健康；100：一般；200：严重；300：店铺冻结；400：关店"
                        },
                        {
                          "treeId": 4046608,
                          "data": [],
                          "children": [],
                          "name": "name",
                          "id": 1827,
                          "type": "String",
                          "required": true,
                          "desc": "体检等级名称"
                        }
                      ],
                      "name": "level",
                      "id": 1827,
                      "type": "Object",
                      "required": true,
                      "desc": "体检等级"
                    },
                    {
                      "treeId": 4046609,
                      "data": [],
                      "children": [],
                      "name": "issue_num",
                      "id": 1827,
                      "type": "Number",
                      "required": true,
                      "desc": "问题数量"
                    },
                    {
                      "treeId": 4046610,
                      "data": [],
                      "children": [],
                      "name": "action_url",
                      "id": 1827,
                      "type": "String",
                      "required": true,
                      "desc": "处理链接"
                    },
                    {
                      "treeId": 4046611,
                      "data": [],
                      "children": [],
                      "name": "shop_status_desc",
                      "id": 1827,
                      "type": "String",
                      "required": true,
                      "desc": "店铺体检状态"
                    }
                  ],
                  "name": "diagnosisResult",
                  "id": 1827,
                  "type": "Object",
                  "required": true,
                  "desc": "体检结果"
                },
                {
                  "treeId": 4046612,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1827,
                  "type": "String",
                  "required": true,
                  "desc": "错误码"
                }
              ],
              "name": "response",
              "id": 1827,
              "type": "Object",
              "required": true,
              "desc": "结果"
            }
          ],
          "id": 1827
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

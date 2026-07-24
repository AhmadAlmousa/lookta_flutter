# query msr list

- Category: AE-Seller (20895)
- Path: `aliexpress.merchant.msr.list`
- Method: `GET/POST`
- Doc ID: `1683`
- Latest update: 2024-08-14 19:04:42
- View count at download: 2108
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20895&path=aliexpress.merchant.msr.list&methodType=GET%2FPOST

## Description

query msr list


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
| channel_seller_id | Number | No | 渠道seller id,不填则默认使用当前登录卖家id （可以在这个API中查询：global.seller.relation.query) |
| channel | String | No | 渠道,填了渠道seller id就需要填渠道信息，跨境为AE_GLOBAL, 本地为AE_LOCAL（可以在这个API中查询：global.seller.relation.query） |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | result |
| &nbsp;&nbsp;&nbsp;data | Object[] | Yes | msr list |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;id | Number | No | id |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;name | String | No | name |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;country | String | No | country |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | success |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | error code |
| &nbsp;&nbsp;&nbsp;error | String | Yes | error |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_merchant_msr_list_response": {
 "result": {
 "data": [
 {
 "country": "TR/EU",
 "name": "name",
 "id": "123"
 }
 ],
 "success": "true",
 "error_code": "null",
 "error": "null"
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "data": [
 {
 "country": "TR/EU",
 "name": "name",
 "id": "123"
 }
 ],
 "success": "true",
 "error_code": "null",
 "error": "null"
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
      "demo": "{   \"data\": [     {       \"name\": \"12343242\",       \"id\": 574     }   ],   \"success\": true,   \"errorCode\": null,   \"error\": null }",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "[     {       \"name\": \"12343242\",       \"id\": 574     }   ]",
          "required": true,
          "paramType": "9",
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
              "paramName": "id",
              "demo": "123",
              "required": false,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4164649,
              "apiId": "303421",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "id",
              "parentId": 4164648,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.Long",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"id\"},{\"en_US\":\"id\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "name",
              "demo": "name",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4164650,
              "apiId": "303421",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "name",
              "parentId": 4164648,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"名称\"},{\"en_US\":\"name\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "2",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "country",
              "demo": "TR/EU",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4164654,
              "apiId": "303421",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "country",
              "parentId": 4164648,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"国家\"},{\"en_US\":\"country\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4164648,
          "apiId": "303421",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4164647,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Object",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"msr列表\"},{\"en_US\":\"msr list\"}]"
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
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4164651,
          "apiId": "303421",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4164647,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"成功\"},{\"en_US\":\"success\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "null",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4164652,
          "apiId": "303421",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4164647,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"},{\"en_US\":\"error code\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error",
          "demo": "null",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4164653,
          "apiId": "303421",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "error",
          "parentId": 4164647,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"},{\"en_US\":\"error\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4164647,
      "apiId": "303421",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "com.alibaba.ae.merchant.profile.authorize.api.response.SellerAuthResponse",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"},{\"en_US\":\"result\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel_seller_id",
      "demo": "200042360",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4164645,
      "apiId": "303421",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道seller id,不填则默认使用当前登录卖家id （可以在这个API中查询：global.seller.relation.query)\"},{\"en_US\":\"渠道seller id,不填则默认使用当前登录卖家id （可以在这个API中查询：global.seller.relation.query)\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel",
      "demo": "AE_GLOBAL",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4164646,
      "apiId": "303421",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道,填了渠道seller id就需要填渠道信息，跨境为AE_GLOBAL, 本地为AE_LOCAL（可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"渠道,填了渠道seller id就需要填渠道信息，跨境为AE_GLOBAL, 本地为AE_LOCAL（可以在这个API中查询：global.seller.relation.query）\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.msr.list\");\nrequest.addApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.addApiParameter(\"channel\", \"AE_GLOBAL\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.msr.list');\n$request->addApiParam('channel_seller_id','200042360');\n$request->addApiParam('channel','AE_GLOBAL');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.msr.list\");\nrequest.AddApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.AddApiParameter(\"channel\", \"AE_GLOBAL\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.msr.list')\nrequest.add_api_parameter(\"channel_seller_id\", \"200042360\")\nrequest.add_api_parameter(\"channel\", \"AE_GLOBAL\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.msr.list')\nrequest.add_api_param('channel_seller_id', '200042360')\nrequest.add_api_param('channel', 'AE_GLOBAL')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.merchant.msr.list' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814471712' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=200042360' \\\n-d 'channel=AE_GLOBAL' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2426,
  "complexResponseCode": "{\n  \"aliexpress_merchant_msr_list_response\": {\n    \"result\": {\n      \"data\": [\n        {\n          \"country\": \"TR/EU\",\n          \"name\": \"name\",\n          \"id\": \"123\"\n        }\n      ],\n      \"success\": \"true\",\n      \"error_code\": \"null\",\n      \"error\": \"null\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"country\": \"TR/EU\",\n        \"name\": \"name\",\n        \"id\": \"123\"\n      }\n    ],\n    \"success\": \"true\",\n    \"error_code\": \"null\",\n    \"error\": \"null\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1683,
    "lastModified": "2024-08-14 19:04:42",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2108,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1683,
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
          "id": 2427
        },
        "title": "query msr list",
        "path": "aliexpress.merchant.msr.list",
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
                  "demo": "{   \"data\": [     {       \"name\": \"12343242\",       \"id\": 574     }   ],   \"success\": true,   \"errorCode\": null,   \"error\": null }",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "[     {       \"name\": \"12343242\",       \"id\": 574     }   ]",
                      "required": true,
                      "paramType": "9",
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
                          "paramName": "id",
                          "demo": "123",
                          "required": false,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4164649,
                          "apiId": "303421",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "id",
                          "parentId": 4164648,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.Long",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"id\"},{\"en_US\":\"id\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "name",
                          "demo": "name",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4164650,
                          "apiId": "303421",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "name",
                          "parentId": 4164648,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"名称\"},{\"en_US\":\"name\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "2",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "country",
                          "demo": "TR/EU",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4164654,
                          "apiId": "303421",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "country",
                          "parentId": 4164648,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"国家\"},{\"en_US\":\"country\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4164648,
                      "apiId": "303421",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4164647,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Object",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"msr列表\"},{\"en_US\":\"msr list\"}]"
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
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4164651,
                      "apiId": "303421",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4164647,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"成功\"},{\"en_US\":\"success\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "null",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4164652,
                      "apiId": "303421",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4164647,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"},{\"en_US\":\"error code\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error",
                      "demo": "null",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4164653,
                      "apiId": "303421",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "error",
                      "parentId": 4164647,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"},{\"en_US\":\"error\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4164647,
                  "apiId": "303421",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "com.alibaba.ae.merchant.profile.authorize.api.response.SellerAuthResponse",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"},{\"en_US\":\"result\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel_seller_id",
                  "demo": "200042360",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4164645,
                  "apiId": "303421",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道seller id,不填则默认使用当前登录卖家id （可以在这个API中查询：global.seller.relation.query)\"},{\"en_US\":\"渠道seller id,不填则默认使用当前登录卖家id （可以在这个API中查询：global.seller.relation.query)\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel",
                  "demo": "AE_GLOBAL",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4164646,
                  "apiId": "303421",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道,填了渠道seller id就需要填渠道信息，跨境为AE_GLOBAL, 本地为AE_LOCAL（可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"渠道,填了渠道seller id就需要填渠道信息，跨境为AE_GLOBAL, 本地为AE_LOCAL（可以在这个API中查询：global.seller.relation.query）\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.msr.list\");\nrequest.addApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.addApiParameter(\"channel\", \"AE_GLOBAL\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.msr.list');\n$request->addApiParam('channel_seller_id','200042360');\n$request->addApiParam('channel','AE_GLOBAL');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.msr.list\");\nrequest.AddApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.AddApiParameter(\"channel\", \"AE_GLOBAL\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.msr.list')\nrequest.add_api_parameter(\"channel_seller_id\", \"200042360\")\nrequest.add_api_parameter(\"channel\", \"AE_GLOBAL\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.msr.list')\nrequest.add_api_param('channel_seller_id', '200042360')\nrequest.add_api_param('channel', 'AE_GLOBAL')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.merchant.msr.list' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814471712' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=200042360' \\\n-d 'channel=AE_GLOBAL' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2426,
              "complexResponseCode": "{\n  \"aliexpress_merchant_msr_list_response\": {\n    \"result\": {\n      \"data\": [\n        {\n          \"country\": \"TR/EU\",\n          \"name\": \"name\",\n          \"id\": \"123\"\n        }\n      ],\n      \"success\": \"true\",\n      \"error_code\": \"null\",\n      \"error\": \"null\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"country\": \"TR/EU\",\n        \"name\": \"name\",\n        \"id\": \"123\"\n      }\n    ],\n    \"success\": \"true\",\n    \"error_code\": \"null\",\n    \"error\": \"null\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2426
        },
        "endpointParams": {
          "data": [],
          "id": 2427
        },
        "lastModified": "2024-08-14 19:04:42",
        "parameters": {
          "data": [
            {
              "treeId": 4164645,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 2427,
              "type": "Number",
              "required": false,
              "desc": "渠道seller id,不填则默认使用当前登录卖家id （可以在这个API中查询：global.seller.relation.query)"
            },
            {
              "treeId": 4164646,
              "data": [],
              "children": [],
              "name": "channel",
              "id": 2427,
              "type": "String",
              "required": false,
              "desc": "渠道,填了渠道seller id就需要填渠道信息，跨境为AE_GLOBAL, 本地为AE_LOCAL（可以在这个API中查询：global.seller.relation.query）"
            }
          ],
          "id": 2427
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2108,
        "desc": "query msr list",
        "outputParameters": {
          "data": [
            {
              "treeId": 4164647,
              "data": [],
              "children": [
                {
                  "treeId": 4164648,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4164649,
                      "data": [],
                      "children": [],
                      "name": "id",
                      "id": 2429,
                      "type": "Number",
                      "required": false,
                      "desc": "id"
                    },
                    {
                      "treeId": 4164650,
                      "data": [],
                      "children": [],
                      "name": "name",
                      "id": 2429,
                      "type": "String",
                      "required": false,
                      "desc": "name"
                    },
                    {
                      "treeId": 4164654,
                      "data": [],
                      "children": [],
                      "name": "country",
                      "id": 2429,
                      "type": "String",
                      "required": false,
                      "desc": "country"
                    }
                  ],
                  "name": "data",
                  "id": 2429,
                  "type": "Object[]",
                  "required": true,
                  "desc": "msr list"
                },
                {
                  "treeId": 4164651,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2429,
                  "type": "Boolean",
                  "required": true,
                  "desc": "success"
                },
                {
                  "treeId": 4164652,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 2429,
                  "type": "String",
                  "required": true,
                  "desc": "error code"
                },
                {
                  "treeId": 4164653,
                  "data": [],
                  "children": [],
                  "name": "error",
                  "id": 2429,
                  "type": "String",
                  "required": true,
                  "desc": "error"
                }
              ],
              "name": "result",
              "id": 2429,
              "type": "Object",
              "required": true,
              "desc": "result"
            }
          ],
          "id": 2429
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

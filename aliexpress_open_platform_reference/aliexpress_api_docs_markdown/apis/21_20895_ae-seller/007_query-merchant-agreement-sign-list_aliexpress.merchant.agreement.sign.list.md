# query merchant agreement sign list

- Category: AE-Seller (20895)
- Path: `aliexpress.merchant.agreement.sign.list`
- Method: `GET/POST`
- Doc ID: `1884`
- Latest update: 2025-05-20 18:37:08
- View count at download: 939
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20895&path=aliexpress.merchant.agreement.sign.list&methodType=GET%2FPOST

## Description

query merchant agreement sign result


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
| channel_seller_id | Number | Yes | channel seller id |
| agreement_id_list | Number[] | Yes | agreement id list |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 响应结果 |
| &nbsp;&nbsp;&nbsp;data | Object[] | Yes | 数据 列表为空或没有指定协议ID的数据时表示商家未签署该协议 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;sign_status | Number | No | 签署状态 0-已过期 1-未签署 2-已签署 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;agreement_id | Number | No | 协议ID |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 成功标识 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误码 |
| &nbsp;&nbsp;&nbsp;error | String | Yes | 错误描述 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_merchant_agreement_sign_list_response": {
 "result": {
 "data": [
 {
 "agreement_id": "57",
 "sign_status": "2"
 }
 ],
 "success": "true",
 "error_code": "null",
 "error": "null"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "data": [
 {
 "agreement_id": "57",
 "sign_status": "2"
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
      "demo": "{     \"data\": [         {             \"sign_status\": 2,             \"agreement_id\": 57         }     ],     \"success\": true,     \"errorCode\": null,     \"error\": null,     \"type\": null }",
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
          "demo": "[     {         \"sign_status\": 2,         \"agreement_id\": 57     } ]",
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
              "paramName": "sign_status",
              "demo": "2",
              "required": false,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4160742,
              "apiId": "303359",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "signStatus",
              "parentId": 4160741,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.Integer",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"签署状态 0-已过期 1-未签署 2-已签署\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "agreement_id",
              "demo": "57",
              "required": false,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4160743,
              "apiId": "303359",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "agreementId",
              "parentId": 4160741,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.Long",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"协议ID\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4160741,
          "apiId": "303359",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4160740,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.util.List",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"数据 列表为空或没有指定协议ID的数据时表示商家未签署该协议\"}]"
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
          "id": 4160744,
          "apiId": "303359",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4160740,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"成功标识\"}]"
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
          "id": 4160745,
          "apiId": "303359",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4160740,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"}]"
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
          "id": 4160746,
          "apiId": "303359",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "error",
          "parentId": 4160740,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误描述\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4160740,
      "apiId": "303359",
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
      "desc": "[{\"zh_CN\":\"响应结果\"}]"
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
      "required": true,
      "paramType": "Number",
      "mappingValue": "seller_id",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4160738,
      "apiId": "303359",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4160737,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"channel seller id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "3",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "agreement_id_list",
      "demo": "[57]",
      "required": true,
      "paramType": "Number[]",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4160739,
      "apiId": "303359",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "agreementIdList",
      "parentId": 4160737,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "java.util.List<java.lang.Long>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"协议ID列表\"},{\"en_US\":\"agreement id list\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.agreement.sign.list\");\nrequest.addApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.addApiParameter(\"agreement_id_list\", \"[57]\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.agreement.sign.list');\n$request->addApiParam('channel_seller_id','200042360');\n$request->addApiParam('agreement_id_list','[57]');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.agreement.sign.list\");\nrequest.AddApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.AddApiParameter(\"agreement_id_list\", \"[57]\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.agreement.sign.list')\nrequest.add_api_parameter(\"channel_seller_id\", \"200042360\")\nrequest.add_api_parameter(\"agreement_id_list\", \"[57]\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.agreement.sign.list')\nrequest.add_api_param('channel_seller_id', '200042360')\nrequest.add_api_param('agreement_id_list', '[57]')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.merchant.agreement.sign.list' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814469825' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=200042360' \\\n-d 'agreement_id_list=%5B57%5D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2722,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_merchant_agreement_sign_list_response\": {\n    \"result\": {\n      \"data\": [\n        {\n          \"agreement_id\": \"57\",\n          \"sign_status\": \"2\"\n        }\n      ],\n      \"success\": \"true\",\n      \"error_code\": \"null\",\n      \"error\": \"null\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"agreement_id\": \"57\",\n        \"sign_status\": \"2\"\n      }\n    ],\n    \"success\": \"true\",\n    \"error_code\": \"null\",\n    \"error\": \"null\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1884,
    "lastModified": "2025-05-20 18:37:08",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 939,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1884,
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
          "id": 2723
        },
        "title": "query merchant agreement sign list",
        "path": "aliexpress.merchant.agreement.sign.list",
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
                  "demo": "{     \"data\": [         {             \"sign_status\": 2,             \"agreement_id\": 57         }     ],     \"success\": true,     \"errorCode\": null,     \"error\": null,     \"type\": null }",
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
                      "demo": "[     {         \"sign_status\": 2,         \"agreement_id\": 57     } ]",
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
                          "paramName": "sign_status",
                          "demo": "2",
                          "required": false,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4160742,
                          "apiId": "303359",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "signStatus",
                          "parentId": 4160741,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.Integer",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"签署状态 0-已过期 1-未签署 2-已签署\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "agreement_id",
                          "demo": "57",
                          "required": false,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4160743,
                          "apiId": "303359",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "agreementId",
                          "parentId": 4160741,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.Long",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"协议ID\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4160741,
                      "apiId": "303359",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4160740,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.util.List",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"数据 列表为空或没有指定协议ID的数据时表示商家未签署该协议\"}]"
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
                      "id": 4160744,
                      "apiId": "303359",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4160740,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"成功标识\"}]"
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
                      "id": 4160745,
                      "apiId": "303359",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4160740,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"}]"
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
                      "id": 4160746,
                      "apiId": "303359",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "error",
                      "parentId": 4160740,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误描述\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4160740,
                  "apiId": "303359",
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
                  "desc": "[{\"zh_CN\":\"响应结果\"}]"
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
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "seller_id",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4160738,
                  "apiId": "303359",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4160737,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"channel seller id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "3",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "agreement_id_list",
                  "demo": "[57]",
                  "required": true,
                  "paramType": "Number[]",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4160739,
                  "apiId": "303359",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "agreementIdList",
                  "parentId": 4160737,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "java.util.List<java.lang.Long>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"协议ID列表\"},{\"en_US\":\"agreement id list\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.merchant.agreement.sign.list\");\nrequest.addApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.addApiParameter(\"agreement_id_list\", \"[57]\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.merchant.agreement.sign.list');\n$request->addApiParam('channel_seller_id','200042360');\n$request->addApiParam('agreement_id_list','[57]');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.merchant.agreement.sign.list\");\nrequest.AddApiParameter(\"channel_seller_id\", \"200042360\");\nrequest.AddApiParameter(\"agreement_id_list\", \"[57]\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.merchant.agreement.sign.list')\nrequest.add_api_parameter(\"channel_seller_id\", \"200042360\")\nrequest.add_api_parameter(\"agreement_id_list\", \"[57]\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.merchant.agreement.sign.list')\nrequest.add_api_param('channel_seller_id', '200042360')\nrequest.add_api_param('agreement_id_list', '[57]')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.merchant.agreement.sign.list' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814469825' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_seller_id=200042360' \\\n-d 'agreement_id_list=%5B57%5D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2722,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_merchant_agreement_sign_list_response\": {\n    \"result\": {\n      \"data\": [\n        {\n          \"agreement_id\": \"57\",\n          \"sign_status\": \"2\"\n        }\n      ],\n      \"success\": \"true\",\n      \"error_code\": \"null\",\n      \"error\": \"null\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"data\": [\n      {\n        \"agreement_id\": \"57\",\n        \"sign_status\": \"2\"\n      }\n    ],\n    \"success\": \"true\",\n    \"error_code\": \"null\",\n    \"error\": \"null\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2722
        },
        "endpointParams": {
          "data": [],
          "id": 2723
        },
        "lastModified": "2025-05-20 18:37:08",
        "parameters": {
          "data": [
            {
              "treeId": 4160738,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 2723,
              "type": "Number",
              "required": true,
              "desc": "channel seller id"
            },
            {
              "treeId": 4160739,
              "data": [],
              "children": [],
              "name": "agreement_id_list",
              "id": 2723,
              "type": "Number[]",
              "required": true,
              "desc": "agreement id list"
            }
          ],
          "id": 2723
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 939,
        "desc": "query merchant agreement sign result",
        "outputParameters": {
          "data": [
            {
              "treeId": 4160740,
              "data": [],
              "children": [
                {
                  "treeId": 4160741,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4160742,
                      "data": [],
                      "children": [],
                      "name": "sign_status",
                      "id": 2725,
                      "type": "Number",
                      "required": false,
                      "desc": "签署状态 0-已过期 1-未签署 2-已签署"
                    },
                    {
                      "treeId": 4160743,
                      "data": [],
                      "children": [],
                      "name": "agreement_id",
                      "id": 2725,
                      "type": "Number",
                      "required": false,
                      "desc": "协议ID"
                    }
                  ],
                  "name": "data",
                  "id": 2725,
                  "type": "Object[]",
                  "required": true,
                  "desc": "数据 列表为空或没有指定协议ID的数据时表示商家未签署该协议"
                },
                {
                  "treeId": 4160744,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2725,
                  "type": "Boolean",
                  "required": true,
                  "desc": "成功标识"
                },
                {
                  "treeId": 4160745,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 2725,
                  "type": "String",
                  "required": true,
                  "desc": "错误码"
                },
                {
                  "treeId": 4160746,
                  "data": [],
                  "children": [],
                  "name": "error",
                  "id": 2725,
                  "type": "String",
                  "required": true,
                  "desc": "错误描述"
                }
              ],
              "name": "result",
              "id": 2725,
              "type": "Object",
              "required": true,
              "desc": "响应结果"
            }
          ],
          "id": 2725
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

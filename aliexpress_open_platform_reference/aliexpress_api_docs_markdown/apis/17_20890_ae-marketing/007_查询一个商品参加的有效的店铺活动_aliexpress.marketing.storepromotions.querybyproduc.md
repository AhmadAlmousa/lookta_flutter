# 查询一个商品参加的有效的店铺活动

- Category: AE-Marketing (20890)
- Path: `aliexpress.marketing.storepromotions.querybyproduct`
- Method: `GET/POST`
- Doc ID: `661`
- Latest update: 2022-04-07 16:11:54
- View count at download: 2262
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20890&path=aliexpress.marketing.storepromotions.querybyproduct&methodType=GET%2FPOST

## Description

查询一个商品参加的所有店铺活动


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
| product_id | Number | No | 商品ID |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| promotion_list | Object[] | No | 活动list |
| &nbsp;&nbsp;&nbsp;promotion_id | Number | No | 活动ID |
| &nbsp;&nbsp;&nbsp;promotion_name | String | No | 活动名称 |
| &nbsp;&nbsp;&nbsp;start_time | String | No | 活动开始时间 |
| &nbsp;&nbsp;&nbsp;end_time | String | No | 活动结束时间 |
| &nbsp;&nbsp;&nbsp;status | String | No | 活动状态 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_marketing_storepromotions_querybyproduct_response": {
 "promotion_list": [
 {
 "start_time": "2018-12-12 12:12:10",
 "promotion_name": "五折专区",
 "end_time": "2018-12-12 12:12:10",
 "promotion_id": "1234567890",
 "status": "Ongoing"
 }
 ]
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "promotion_list": [
 {
 "start_time": "2018-12-12 12:12:10",
 "promotion_name": "五折专区",
 "end_time": "2018-12-12 12:12:10",
 "promotion_id": "1234567890",
 "status": "Ongoing"
 }
 ],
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
      "paramName": "promotion_list",
      "demo": "[]",
      "required": false,
      "paramType": "9",
      "mappingValue": "result->promotion_list",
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
          "paramName": "promotion_id",
          "demo": "1234567890",
          "required": false,
          "paramType": "2",
          "mappingValue": "result->promotion_list->promotion_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1968820,
          "apiId": "186141",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "promotionId",
          "parentId": 1963880,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动ID\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "promotion_name",
          "demo": "五折专区",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->promotion_list->promotion_name",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1968821,
          "apiId": "186141",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "promotionName",
          "parentId": 1963880,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动名称\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "start_time",
          "demo": "2018-12-12 12:12:10",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->promotion_list->start_time",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1968822,
          "apiId": "186141",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "startTime",
          "parentId": 1963880,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动开始时间\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "end_time",
          "demo": "2018-12-12 12:12:10",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->promotion_list->end_time",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1968823,
          "apiId": "186141",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "endTime",
          "parentId": 1963880,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动结束时间\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "status",
          "demo": "Ongoing",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->promotion_list->status",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1968824,
          "apiId": "186141",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "status",
          "parentId": 1963880,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动状态\"}]"
        }
      ],
      "maxListSize": "",
      "id": 1963880,
      "apiId": "186141",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 1963879,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.List<com.alibaba.global.merchant.promotion.open.api.model.PromotionSimpleInfoDTO>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"活动list\"}]"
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
      "paramName": "product_id",
      "demo": "123456789",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1963878,
      "apiId": "186141",
      "docVisible": false,
      "paramOrder": "1",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"商品ID\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.marketing.storepromotions.querybyproduct\");\nrequest.addApiParameter(\"product_id\", \"123456789\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.marketing.storepromotions.querybyproduct');\n$request->addApiParam('product_id','123456789');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.marketing.storepromotions.querybyproduct\");\nrequest.AddApiParameter(\"product_id\", \"123456789\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.marketing.storepromotions.querybyproduct')\nrequest.add_api_parameter(\"product_id\", \"123456789\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.marketing.storepromotions.querybyproduct')\nrequest.add_api_param('product_id', '123456789')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.marketing.storepromotions.querybyproduct' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814406424' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'product_id=123456789' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 394,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_marketing_storepromotions_querybyproduct_response\": {\n    \"promotion_list\": [\n      {\n        \"start_time\": \"2018-12-12 12:12:10\",\n        \"promotion_name\": \"五折专区\",\n        \"end_time\": \"2018-12-12 12:12:10\",\n        \"promotion_id\": \"1234567890\",\n        \"status\": \"Ongoing\"\n      }\n    ]\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"promotion_list\": [\n    {\n      \"start_time\": \"2018-12-12 12:12:10\",\n      \"promotion_name\": \"五折专区\",\n      \"end_time\": \"2018-12-12 12:12:10\",\n      \"promotion_id\": \"1234567890\",\n      \"status\": \"Ongoing\"\n    }\n  ],\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 661,
    "lastModified": "2022-04-07 16:11:54",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2262,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 661,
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
          "id": 395
        },
        "title": "查询一个商品参加的有效的店铺活动",
        "path": "aliexpress.marketing.storepromotions.querybyproduct",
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
                  "paramName": "promotion_list",
                  "demo": "[]",
                  "required": false,
                  "paramType": "9",
                  "mappingValue": "result->promotion_list",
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
                      "paramName": "promotion_id",
                      "demo": "1234567890",
                      "required": false,
                      "paramType": "2",
                      "mappingValue": "result->promotion_list->promotion_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1968820,
                      "apiId": "186141",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "promotionId",
                      "parentId": 1963880,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动ID\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "promotion_name",
                      "demo": "五折专区",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->promotion_list->promotion_name",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1968821,
                      "apiId": "186141",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "promotionName",
                      "parentId": 1963880,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动名称\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "start_time",
                      "demo": "2018-12-12 12:12:10",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->promotion_list->start_time",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1968822,
                      "apiId": "186141",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "startTime",
                      "parentId": 1963880,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动开始时间\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "end_time",
                      "demo": "2018-12-12 12:12:10",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->promotion_list->end_time",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1968823,
                      "apiId": "186141",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "endTime",
                      "parentId": 1963880,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动结束时间\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "status",
                      "demo": "Ongoing",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->promotion_list->status",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1968824,
                      "apiId": "186141",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "status",
                      "parentId": 1963880,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动状态\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 1963880,
                  "apiId": "186141",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 1963879,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.List<com.alibaba.global.merchant.promotion.open.api.model.PromotionSimpleInfoDTO>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"活动list\"}]"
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
                  "paramName": "product_id",
                  "demo": "123456789",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1963878,
                  "apiId": "186141",
                  "docVisible": false,
                  "paramOrder": "1",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"商品ID\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.marketing.storepromotions.querybyproduct\");\nrequest.addApiParameter(\"product_id\", \"123456789\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.marketing.storepromotions.querybyproduct');\n$request->addApiParam('product_id','123456789');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.marketing.storepromotions.querybyproduct\");\nrequest.AddApiParameter(\"product_id\", \"123456789\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.marketing.storepromotions.querybyproduct')\nrequest.add_api_parameter(\"product_id\", \"123456789\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.marketing.storepromotions.querybyproduct')\nrequest.add_api_param('product_id', '123456789')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.marketing.storepromotions.querybyproduct' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814406424' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'product_id=123456789' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 394,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_marketing_storepromotions_querybyproduct_response\": {\n    \"promotion_list\": [\n      {\n        \"start_time\": \"2018-12-12 12:12:10\",\n        \"promotion_name\": \"五折专区\",\n        \"end_time\": \"2018-12-12 12:12:10\",\n        \"promotion_id\": \"1234567890\",\n        \"status\": \"Ongoing\"\n      }\n    ]\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"promotion_list\": [\n    {\n      \"start_time\": \"2018-12-12 12:12:10\",\n      \"promotion_name\": \"五折专区\",\n      \"end_time\": \"2018-12-12 12:12:10\",\n      \"promotion_id\": \"1234567890\",\n      \"status\": \"Ongoing\"\n    }\n  ],\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 394
        },
        "endpointParams": {
          "data": [],
          "id": 395
        },
        "lastModified": "2022-04-07 16:11:54",
        "parameters": {
          "data": [
            {
              "treeId": 1963878,
              "data": [],
              "children": [],
              "name": "product_id",
              "id": 395,
              "type": "Number",
              "required": false,
              "desc": "商品ID"
            }
          ],
          "id": 395
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2262,
        "desc": "查询一个商品参加的所有店铺活动",
        "outputParameters": {
          "data": [
            {
              "treeId": 1963880,
              "data": [],
              "children": [
                {
                  "treeId": 1968820,
                  "data": [],
                  "children": [],
                  "name": "promotion_id",
                  "id": 800,
                  "type": "Number",
                  "required": false,
                  "desc": "活动ID"
                },
                {
                  "treeId": 1968821,
                  "data": [],
                  "children": [],
                  "name": "promotion_name",
                  "id": 800,
                  "type": "String",
                  "required": false,
                  "desc": "活动名称"
                },
                {
                  "treeId": 1968822,
                  "data": [],
                  "children": [],
                  "name": "start_time",
                  "id": 800,
                  "type": "String",
                  "required": false,
                  "desc": "活动开始时间"
                },
                {
                  "treeId": 1968823,
                  "data": [],
                  "children": [],
                  "name": "end_time",
                  "id": 800,
                  "type": "String",
                  "required": false,
                  "desc": "活动结束时间"
                },
                {
                  "treeId": 1968824,
                  "data": [],
                  "children": [],
                  "name": "status",
                  "id": 800,
                  "type": "String",
                  "required": false,
                  "desc": "活动状态"
                }
              ],
              "name": "promotion_list",
              "id": 800,
              "type": "Object[]",
              "required": false,
              "desc": "活动list"
            }
          ],
          "id": 800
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

# 修改店铺限时限量活动

- Category: AE-Marketing (20890)
- Path: `aliexpress.marketing.limitdiscountpromotion.edit`
- Method: `GET/POST`
- Doc ID: `511`
- Latest update: 2022-03-30 11:41:21
- View count at download: 2036
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20890&path=aliexpress.marketing.limitdiscountpromotion.edit&methodType=GET%2FPOST

## Description

修改店铺限时限量活动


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
| param_limited_disc_input_dto | Object | No | 输入参数 |
| &nbsp;&nbsp;&nbsp;promotion_end_time | String | Yes | 活动结束时间 |
| &nbsp;&nbsp;&nbsp;promotion_id | Number | Yes | 活动id |
| &nbsp;&nbsp;&nbsp;promotion_name | String | Yes | 活动名称 |
| &nbsp;&nbsp;&nbsp;promotion_start_time | String | Yes | 活动开始时间 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| target | Object | No | target |
| &nbsp;&nbsp;&nbsp;conflict_products | String | No | 冲突的商品集合 |
| time_stamp | String | No | timeStamp |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_marketing_limitdiscountpromotion_edit_response": {
 "target": {
 "conflict_products": "111"
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "target": {
 "conflict_products": "111"
 }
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
      "paramName": "target",
      "demo": "",
      "required": false,
      "paramType": "4",
      "mappingValue": "result->target",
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
          "paramName": "conflict_products",
          "demo": "111",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->target->conflict_products",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1396606,
          "apiId": "164848",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "conflictProducts",
          "parentId": 1396605,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"冲突的商品集合\"}]"
        }
      ],
      "maxListSize": "",
      "id": 1396605,
      "apiId": "164848",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "target",
      "parentId": 1396601,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.marketing.AeopLimitedProductResultDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"target\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "time_stamp",
      "demo": "",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->time_stamp",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1396607,
      "apiId": "164848",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "timeStamp",
      "parentId": 1396601,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.Date",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"timeStamp\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "2",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "param_limited_disc_input_dto",
      "demo": "",
      "required": false,
      "paramType": "Object",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "promotion_end_time",
          "demo": "2018-12-12 12:12:12",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1396597,
          "apiId": "164848",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "promotionEndTime",
          "parentId": 1396595,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动结束时间\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "promotion_id",
          "demo": "222",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1396598,
          "apiId": "164848",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "promotionId",
          "parentId": 1396595,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动id\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "promotion_name",
          "demo": "1111",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1396599,
          "apiId": "164848",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "promotionName",
          "parentId": 1396595,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动名称\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "promotion_start_time",
          "demo": "2018-12-12 12:12:12",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1396600,
          "apiId": "164848",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "promotionStartTime",
          "parentId": 1396595,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"活动开始时间\"}]"
        }
      ],
      "maxListSize": "",
      "id": 1396595,
      "apiId": "164848",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "",
      "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.marketing.AeopLimitedDiscInputDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"输入参数\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.marketing.limitdiscountpromotion.edit\");\nrequest.addApiParameter(\"param_limited_disc_input_dto\", \"{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.marketing.limitdiscountpromotion.edit');\n$request->addApiParam('param_limited_disc_input_dto','{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.marketing.limitdiscountpromotion.edit\");\nrequest.AddApiParameter(\"param_limited_disc_input_dto\", \"{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.marketing.limitdiscountpromotion.edit')\nrequest.add_api_parameter(\"param_limited_disc_input_dto\", \"{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.marketing.limitdiscountpromotion.edit')\nrequest.add_api_param('param_limited_disc_input_dto', '{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.marketing.limitdiscountpromotion.edit' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814401204' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param_limited_disc_input_dto=%7B%22promotion_name%22%3A%221111%22%2C%22promotion_start_time%22%3A%222018-12-12+12%3A12%3A12%22%2C%22promotion_id%22%3A%22222%22%2C%22promotion_end_time%22%3A%222018-12-12+12%3A12%3A12%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 133,
  "complexResponseCode": "{\n  \"aliexpress_marketing_limitdiscountpromotion_edit_response\": {\n    \"target\": {\n      \"conflict_products\": \"111\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"target\": {\n    \"conflict_products\": \"111\"\n  }\n}"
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
    "id": 511,
    "lastModified": "2022-03-30 11:41:21",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2036,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 511,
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
          "id": 134
        },
        "title": "修改店铺限时限量活动",
        "path": "aliexpress.marketing.limitdiscountpromotion.edit",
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
                  "paramName": "target",
                  "demo": "",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "result->target",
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
                      "paramName": "conflict_products",
                      "demo": "111",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->target->conflict_products",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1396606,
                      "apiId": "164848",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "conflictProducts",
                      "parentId": 1396605,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"冲突的商品集合\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 1396605,
                  "apiId": "164848",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "target",
                  "parentId": 1396601,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.marketing.AeopLimitedProductResultDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"target\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "time_stamp",
                  "demo": "",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->time_stamp",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1396607,
                  "apiId": "164848",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "timeStamp",
                  "parentId": 1396601,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.Date",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"timeStamp\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "2",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "param_limited_disc_input_dto",
                  "demo": "",
                  "required": false,
                  "paramType": "Object",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "promotion_end_time",
                      "demo": "2018-12-12 12:12:12",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1396597,
                      "apiId": "164848",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "promotionEndTime",
                      "parentId": 1396595,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动结束时间\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "promotion_id",
                      "demo": "222",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1396598,
                      "apiId": "164848",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "promotionId",
                      "parentId": 1396595,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动id\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "promotion_name",
                      "demo": "1111",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1396599,
                      "apiId": "164848",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "promotionName",
                      "parentId": 1396595,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动名称\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "promotion_start_time",
                      "demo": "2018-12-12 12:12:12",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1396600,
                      "apiId": "164848",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "promotionStartTime",
                      "parentId": 1396595,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"活动开始时间\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 1396595,
                  "apiId": "164848",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.marketing.AeopLimitedDiscInputDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"输入参数\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.marketing.limitdiscountpromotion.edit\");\nrequest.addApiParameter(\"param_limited_disc_input_dto\", \"{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.marketing.limitdiscountpromotion.edit');\n$request->addApiParam('param_limited_disc_input_dto','{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.marketing.limitdiscountpromotion.edit\");\nrequest.AddApiParameter(\"param_limited_disc_input_dto\", \"{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.marketing.limitdiscountpromotion.edit')\nrequest.add_api_parameter(\"param_limited_disc_input_dto\", \"{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.marketing.limitdiscountpromotion.edit')\nrequest.add_api_param('param_limited_disc_input_dto', '{\\\"promotion_name\\\":\\\"1111\\\",\\\"promotion_start_time\\\":\\\"2018-12-12 12:12:12\\\",\\\"promotion_id\\\":\\\"222\\\",\\\"promotion_end_time\\\":\\\"2018-12-12 12:12:12\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.marketing.limitdiscountpromotion.edit' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814401204' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param_limited_disc_input_dto=%7B%22promotion_name%22%3A%221111%22%2C%22promotion_start_time%22%3A%222018-12-12+12%3A12%3A12%22%2C%22promotion_id%22%3A%22222%22%2C%22promotion_end_time%22%3A%222018-12-12+12%3A12%3A12%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 133,
              "complexResponseCode": "{\n  \"aliexpress_marketing_limitdiscountpromotion_edit_response\": {\n    \"target\": {\n      \"conflict_products\": \"111\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"target\": {\n    \"conflict_products\": \"111\"\n  }\n}"
            }
          ],
          "id": 133
        },
        "endpointParams": {
          "data": [],
          "id": 134
        },
        "lastModified": "2022-03-30 11:41:21",
        "parameters": {
          "data": [
            {
              "treeId": 1396595,
              "data": [],
              "children": [
                {
                  "treeId": 1396597,
                  "data": [],
                  "children": [],
                  "name": "promotion_end_time",
                  "id": 134,
                  "type": "String",
                  "required": true,
                  "desc": "活动结束时间"
                },
                {
                  "treeId": 1396598,
                  "data": [],
                  "children": [],
                  "name": "promotion_id",
                  "id": 134,
                  "type": "Number",
                  "required": true,
                  "desc": "活动id"
                },
                {
                  "treeId": 1396599,
                  "data": [],
                  "children": [],
                  "name": "promotion_name",
                  "id": 134,
                  "type": "String",
                  "required": true,
                  "desc": "活动名称"
                },
                {
                  "treeId": 1396600,
                  "data": [],
                  "children": [],
                  "name": "promotion_start_time",
                  "id": 134,
                  "type": "String",
                  "required": true,
                  "desc": "活动开始时间"
                }
              ],
              "name": "param_limited_disc_input_dto",
              "id": 134,
              "type": "Object",
              "required": false,
              "desc": "输入参数"
            }
          ],
          "id": 134
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2036,
        "desc": "修改店铺限时限量活动",
        "outputParameters": {
          "data": [
            {
              "treeId": 1396605,
              "data": [],
              "children": [
                {
                  "treeId": 1396606,
                  "data": [],
                  "children": [],
                  "name": "conflict_products",
                  "id": 537,
                  "type": "String",
                  "required": false,
                  "desc": "冲突的商品集合"
                }
              ],
              "name": "target",
              "id": 537,
              "type": "Object",
              "required": false,
              "desc": "target"
            },
            {
              "treeId": 1396607,
              "data": [],
              "children": [],
              "name": "time_stamp",
              "id": 537,
              "type": "String",
              "required": false,
              "desc": "timeStamp"
            }
          ],
          "id": 537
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

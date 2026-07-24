# 商家有权限发布的渠道品牌列表查询

- Category: MIRAVIA-Seller (21391)
- Path: `arise.seller.brands.list`
- Method: `get`
- Doc ID: `1042`
- Latest update: 2022-09-08 18:50:01
- View count at download: 2165
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21391&path=arise.seller.brands.list&methodType=get

## Description

获取商家有权限发布的渠道品牌列表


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
| channel_seller_id | Number | Yes | 渠道账号ID |
| channel | String | Yes | 渠道 |
| locale | String | Yes | 语言 ： en_US |
| category_id | Number | Yes | 渠道叶子类目ID。请isv做好前置校验，只有叶子类目才能查询到品牌数据 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| brand_list | Object[] | Yes | 品牌列表 |
| &nbsp;&nbsp;&nbsp;brand_name | String | Yes | 品牌名称 |
| &nbsp;&nbsp;&nbsp;brand_id | Number | Yes | 品牌ID |
| &nbsp;&nbsp;&nbsp;channel | String | Yes | 渠道 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "arise_seller_brands_list_response": {
 "brand_list": [
 {
 "channel": "ARISE_ES",
 "brand_name": "nike",
 "brand_id": "20034"
 }
 ]
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "brand_list": [
 {
 "channel": "ARISE_ES",
 "brand_name": "nike",
 "brand_id": "20034"
 }
 ]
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
      "paramName": "brand_list",
      "demo": "[]",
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
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "brand_name",
          "demo": "nike",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4022349,
          "apiId": "300417",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "brandName",
          "parentId": 4022348,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"品牌名称\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "brand_id",
          "demo": "20034",
          "required": true,
          "paramType": "2",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4022352,
          "apiId": "300417",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "brandId",
          "parentId": 4022348,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"品牌ID\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel",
          "demo": "ARISE_ES",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4022353,
          "apiId": "300417",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channel",
          "parentId": 4022348,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4022348,
      "apiId": "300417",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "brandList",
      "parentId": 4022342,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.util.List<com.alibaba.csp.api.client.category.dto.arise.res.AriseBrandDTO>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"品牌列表\"}]"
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
      "demo": "1001",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4022334,
      "apiId": "300417",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4022333,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道账号ID\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "channel",
      "demo": "ARISE_ES",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4022337,
      "apiId": "300417",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channel",
      "parentId": 4022333,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "locale",
      "demo": "en_US",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4022340,
      "apiId": "300417",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "locale",
      "parentId": 4022333,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"语言 ： en_US\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "category_id",
      "demo": "10001",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4022341,
      "apiId": "300417",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "categoryId",
      "parentId": 4022333,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道叶子类目ID。请isv做好前置校验，只有叶子类目才能查询到品牌数据\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"arise.seller.brands.list\");\nrequest.setHttpMethod(\"GET\");\nrequest.addApiParameter(\"channel_seller_id\", \"1001\");\nrequest.addApiParameter(\"channel\", \"ARISE_ES\");\nrequest.addApiParameter(\"locale\", \"en_US\");\nrequest.addApiParameter(\"category_id\", \"10001\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('arise.seller.brands.list','GET');\n$request->addApiParam('channel_seller_id','1001');\n$request->addApiParam('channel','ARISE_ES');\n$request->addApiParam('locale','en_US');\n$request->addApiParam('category_id','10001');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"arise.seller.brands.list\");\nrequest.SetHttpMethod(\"GET\");\nrequest.AddApiParameter(\"channel_seller_id\", \"1001\");\nrequest.AddApiParameter(\"channel\", \"ARISE_ES\");\nrequest.AddApiParameter(\"locale\", \"en_US\");\nrequest.AddApiParameter(\"category_id\", \"10001\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('arise.seller.brands.list','GET')\nrequest.add_api_parameter(\"channel_seller_id\", \"1001\")\nrequest.add_api_parameter(\"channel\", \"ARISE_ES\")\nrequest.add_api_parameter(\"locale\", \"en_US\")\nrequest.add_api_parameter(\"category_id\", \"10001\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('arise.seller.brands.list','GET')\nrequest.add_api_param('channel_seller_id', '1001')\nrequest.add_api_param('channel', 'ARISE_ES')\nrequest.add_api_param('locale', 'en_US')\nrequest.add_api_param('category_id', '10001')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X GET url + 'arise.seller.brands.list?timestamp=1782814758654&app_key=12345678&sign_method=sha256&sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC&access_token=37c66819338b4562e17675b8c5c4dbd0&channel_seller_id=1001&channel=ARISE_ES&locale=en_US&category_id=10001'",
      "lang": "CURL"
    }
  ],
  "id": 1211,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"arise_seller_brands_list_response\": {\n    \"brand_list\": [\n      {\n        \"channel\": \"ARISE_ES\",\n        \"brand_name\": \"nike\",\n        \"brand_id\": \"20034\"\n      }\n    ]\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"brand_list\": [\n    {\n      \"channel\": \"ARISE_ES\",\n      \"brand_name\": \"nike\",\n      \"brand_id\": \"20034\"\n    }\n  ]\n}"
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
    "id": 1042,
    "lastModified": "2022-09-08 18:50:01",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2165,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "get",
        "docId": 1042,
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
          "id": 1212
        },
        "title": "商家有权限发布的渠道品牌列表查询",
        "path": "arise.seller.brands.list",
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
                  "paramName": "brand_list",
                  "demo": "[]",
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
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "brand_name",
                      "demo": "nike",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4022349,
                      "apiId": "300417",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "brandName",
                      "parentId": 4022348,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"品牌名称\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "brand_id",
                      "demo": "20034",
                      "required": true,
                      "paramType": "2",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4022352,
                      "apiId": "300417",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "brandId",
                      "parentId": 4022348,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"品牌ID\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel",
                      "demo": "ARISE_ES",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4022353,
                      "apiId": "300417",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channel",
                      "parentId": 4022348,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4022348,
                  "apiId": "300417",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "brandList",
                  "parentId": 4022342,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.util.List<com.alibaba.csp.api.client.category.dto.arise.res.AriseBrandDTO>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"品牌列表\"}]"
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
                  "demo": "1001",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4022334,
                  "apiId": "300417",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4022333,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道账号ID\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "channel",
                  "demo": "ARISE_ES",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4022337,
                  "apiId": "300417",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channel",
                  "parentId": 4022333,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "locale",
                  "demo": "en_US",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4022340,
                  "apiId": "300417",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "locale",
                  "parentId": 4022333,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"语言 ： en_US\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "category_id",
                  "demo": "10001",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4022341,
                  "apiId": "300417",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "categoryId",
                  "parentId": 4022333,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道叶子类目ID。请isv做好前置校验，只有叶子类目才能查询到品牌数据\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"arise.seller.brands.list\");\nrequest.setHttpMethod(\"GET\");\nrequest.addApiParameter(\"channel_seller_id\", \"1001\");\nrequest.addApiParameter(\"channel\", \"ARISE_ES\");\nrequest.addApiParameter(\"locale\", \"en_US\");\nrequest.addApiParameter(\"category_id\", \"10001\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('arise.seller.brands.list','GET');\n$request->addApiParam('channel_seller_id','1001');\n$request->addApiParam('channel','ARISE_ES');\n$request->addApiParam('locale','en_US');\n$request->addApiParam('category_id','10001');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"arise.seller.brands.list\");\nrequest.SetHttpMethod(\"GET\");\nrequest.AddApiParameter(\"channel_seller_id\", \"1001\");\nrequest.AddApiParameter(\"channel\", \"ARISE_ES\");\nrequest.AddApiParameter(\"locale\", \"en_US\");\nrequest.AddApiParameter(\"category_id\", \"10001\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('arise.seller.brands.list','GET')\nrequest.add_api_parameter(\"channel_seller_id\", \"1001\")\nrequest.add_api_parameter(\"channel\", \"ARISE_ES\")\nrequest.add_api_parameter(\"locale\", \"en_US\")\nrequest.add_api_parameter(\"category_id\", \"10001\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('arise.seller.brands.list','GET')\nrequest.add_api_param('channel_seller_id', '1001')\nrequest.add_api_param('channel', 'ARISE_ES')\nrequest.add_api_param('locale', 'en_US')\nrequest.add_api_param('category_id', '10001')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X GET url + 'arise.seller.brands.list?timestamp=1782814758654&app_key=12345678&sign_method=sha256&sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC&access_token=37c66819338b4562e17675b8c5c4dbd0&channel_seller_id=1001&channel=ARISE_ES&locale=en_US&category_id=10001'",
                  "lang": "CURL"
                }
              ],
              "id": 1211,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"arise_seller_brands_list_response\": {\n    \"brand_list\": [\n      {\n        \"channel\": \"ARISE_ES\",\n        \"brand_name\": \"nike\",\n        \"brand_id\": \"20034\"\n      }\n    ]\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"brand_list\": [\n    {\n      \"channel\": \"ARISE_ES\",\n      \"brand_name\": \"nike\",\n      \"brand_id\": \"20034\"\n    }\n  ]\n}"
            }
          ],
          "id": 1211
        },
        "endpointParams": {
          "data": [],
          "id": 1212
        },
        "lastModified": "2022-09-08 18:50:01",
        "parameters": {
          "data": [
            {
              "treeId": 4022334,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 1212,
              "type": "Number",
              "required": true,
              "desc": "渠道账号ID"
            },
            {
              "treeId": 4022337,
              "data": [],
              "children": [],
              "name": "channel",
              "id": 1212,
              "type": "String",
              "required": true,
              "desc": "渠道"
            },
            {
              "treeId": 4022340,
              "data": [],
              "children": [],
              "name": "locale",
              "id": 1212,
              "type": "String",
              "required": true,
              "desc": "语言 ： en_US"
            },
            {
              "treeId": 4022341,
              "data": [],
              "children": [],
              "name": "category_id",
              "id": 1212,
              "type": "Number",
              "required": true,
              "desc": "渠道叶子类目ID。请isv做好前置校验，只有叶子类目才能查询到品牌数据"
            }
          ],
          "id": 1212
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2165,
        "desc": "获取商家有权限发布的渠道品牌列表",
        "outputParameters": {
          "data": [
            {
              "treeId": 4022348,
              "data": [],
              "children": [
                {
                  "treeId": 4022349,
                  "data": [],
                  "children": [],
                  "name": "brand_name",
                  "id": 1214,
                  "type": "String",
                  "required": true,
                  "desc": "品牌名称"
                },
                {
                  "treeId": 4022352,
                  "data": [],
                  "children": [],
                  "name": "brand_id",
                  "id": 1214,
                  "type": "Number",
                  "required": true,
                  "desc": "品牌ID"
                },
                {
                  "treeId": 4022353,
                  "data": [],
                  "children": [],
                  "name": "channel",
                  "id": 1214,
                  "type": "String",
                  "required": true,
                  "desc": "渠道"
                }
              ],
              "name": "brand_list",
              "id": 1214,
              "type": "Object[]",
              "required": true,
              "desc": "品牌列表"
            }
          ],
          "id": 1214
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

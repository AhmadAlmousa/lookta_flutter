# Obtain sub category info under a specific category

- Category: AE-Category&Attributes (20897)
- Path: `aliexpress.category.tree.list`
- Method: `get`
- Doc ID: `990`
- Latest update: 2022-07-28 13:54:10
- View count at download: 7779
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20897&path=aliexpress.category.tree.list&methodType=get

## Description

Query sub-level category info, set category_id as 0 to get the list of first-level categories. When only_with_permission = true, only the categories that current seller has permissions will be returned.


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
| channel_seller_id | Number | No | If not passed, the data of the corresponding AE ordinary account will be queried by default. For the channel seller ID (which can be queried in this API: global.seller.relation.query), please use the channel_seller_id |
| only_with_permission | Boolean | No | whether only query categories with permission |
| channel | String | No | Channel (can be queried in this API: global.seller.relation.query) |
| category_id | Number | No | category id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| aeop_post_category_list | Object[] | Yes | sub category info list |
| &nbsp;&nbsp;&nbsp;features | Object | Yes | category feature, which contains extra data of current category |
| &nbsp;&nbsp;&nbsp;names | Object | Yes | mulit-language name of current category |
| &nbsp;&nbsp;&nbsp;id | Number | Yes | category id |
| &nbsp;&nbsp;&nbsp;isleaf | Boolean | Yes | whether is leaf category(you are only allowed to post product under leaf category) |
| &nbsp;&nbsp;&nbsp;level | String | No | category level |
| success | String | Yes | success |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 42001 | Category not found, please input valid category id | Please complete the corresponding parameter information which mentatined in the error_msg |
| 10005 | param is null | param is null |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_category_tree_list_response": {
 "success": "true",
 "aeop_post_category_list": [
 {
 "features": {
 "AE_FEATURE_UserDefineSalesProperty": "ES",
 "AE_FEATURE_CAR_TYPE": "car"
 },
 "names": {
 "ru": "Оборудование связи",
 "pt": "Equipamentos de comunica??o",
 "in": "Peralatan komunikasi",
 "en": "Communication Equipment",
 "fr": "?quipements de Communication",
 "zh": "通信设备",
 "es": "Equipos de comunicación"
 },
 "level": "2",
 "id": "100001204",
 "isleaf": "false"
 }
 ]
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "success": "true",
 "aeop_post_category_list": [
 {
 "features": {
 "AE_FEATURE_UserDefineSalesProperty": "ES",
 "AE_FEATURE_CAR_TYPE": "car"
 },
 "names": {
 "ru": "Оборудование связи",
 "pt": "Equipamentos de comunica??o",
 "in": "Peralatan komunikasi",
 "en": "Communication Equipment",
 "fr": "?quipements de Communication",
 "zh": "通信设备",
 "es": "Equipos de comunicación"
 },
 "level": "2",
 "id": "100001204",
 "isleaf": "false"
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
      "paramName": "aeop_post_category_list",
      "demo": "{}",
      "required": true,
      "paramType": "9",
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
          "paramName": "features",
          "demo": "{\"AE_FEATURE_CAR_TYPE\":\"car\",\"AE_FEATURE_UserDefineSalesProperty\":\"ES\"}",
          "required": true,
          "paramType": "4",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4138880,
          "apiId": "303034",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "features",
          "parentId": 4138879,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.util.Map<java.lang.String, java.lang.String>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"类目特征的map。AE_FEATURE_CAR_TYPE ： 当前类目是否支持车型库API，value为 汽车：\\\"car\\\" 、摩托车：\\\"motor\\\"。AE_FEATURE_UserDefineSalesProperty ：分国家是否支持销售属性自定义，value为对应的国家。\"},{\"en_US\":\"category feature, which contains extra data of current category\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "names",
          "demo": "{\"ru\":\"Оборудование связи\",\"pt\":\"Equipamentos de comunica??o\",\"in\":\"Peralatan komunikasi\",\"en\":\"Communication Equipment\",\"fr\":\"?quipements de Communication\",\"zh\":\"通信设备\",\"es\":\"Equipos de comunicación\"}",
          "required": true,
          "paramType": "4",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4138881,
          "apiId": "303034",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "names",
          "parentId": 4138879,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.util.Map<java.lang.String, java.lang.String>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"类目多语言名称\"},{\"en_US\":\"mulit-language name of current category\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "id",
          "demo": "100001204",
          "required": true,
          "paramType": "2",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4138883,
          "apiId": "303034",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "id",
          "parentId": 4138879,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "int",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"发布类目ID\"},{\"en_US\":\"category id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "isleaf",
          "demo": "false",
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4138884,
          "apiId": "303034",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "isleaf",
          "parentId": 4138879,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否叶子发布类目\"},{\"en_US\":\"whether is leaf category(you are only allowed to post product under leaf category)\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "level",
          "demo": "2",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4138885,
          "apiId": "303034",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "level",
          "parentId": 4138879,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "int",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"发布类目层级\"},{\"en_US\":\"category level\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4138879,
      "apiId": "303034",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "aeopPostCategoryList",
      "parentId": 4138878,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.util.List<com.alibaba.intl.ae.biz.aeop.share.dataobject.category.AeopPostCategoryDTO>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回的子类目信息\"},{\"en_US\":\"sub category info list\"}]"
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
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4138888,
      "apiId": "303034",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4138878,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求成功\"},{\"en_US\":\"success\"}]"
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
      "demo": "2671514005",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4138871,
      "apiId": "303034",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelSellerId",
      "parentId": 4138869,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"不传默认查询对应的AE的普通账号数据，渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"},{\"en_US\":\"If not passed, the data of the corresponding AE ordinary account will be queried by default. For the channel seller ID (which can be queried in this API: global.seller.relation.query), please use the channel_seller_id\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "only_with_permission",
      "demo": "true",
      "required": false,
      "paramType": "Boolean",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4138873,
      "apiId": "303034",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "onlyWithPermission",
      "parentId": 4138869,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否只查询有权限的类目\"},{\"en_US\":\"whether only query categories with permission\"}]"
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
      "id": 4138874,
      "apiId": "303034",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channel",
      "parentId": 4138869,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"Channel (can be queried in this API: global.seller.relation.query)\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "category_id",
      "demo": "0",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4138877,
      "apiId": "303034",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "categoryId",
      "parentId": 4138869,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"类目id\"},{\"en_US\":\"category id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.category.tree.list\");\nrequest.setHttpMethod(\"GET\");\nrequest.addApiParameter(\"channel_seller_id\", \"2671514005\");\nrequest.addApiParameter(\"only_with_permission\", \"true\");\nrequest.addApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.addApiParameter(\"category_id\", \"0\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.category.tree.list','GET');\n$request->addApiParam('channel_seller_id','2671514005');\n$request->addApiParam('only_with_permission','true');\n$request->addApiParam('channel','AE_GLOBAL');\n$request->addApiParam('category_id','0');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.category.tree.list\");\nrequest.SetHttpMethod(\"GET\");\nrequest.AddApiParameter(\"channel_seller_id\", \"2671514005\");\nrequest.AddApiParameter(\"only_with_permission\", \"true\");\nrequest.AddApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.AddApiParameter(\"category_id\", \"0\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.category.tree.list','GET')\nrequest.add_api_parameter(\"channel_seller_id\", \"2671514005\")\nrequest.add_api_parameter(\"only_with_permission\", \"true\")\nrequest.add_api_parameter(\"channel\", \"AE_GLOBAL\")\nrequest.add_api_parameter(\"category_id\", \"0\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.category.tree.list','GET')\nrequest.add_api_param('channel_seller_id', '2671514005')\nrequest.add_api_param('only_with_permission', 'true')\nrequest.add_api_param('channel', 'AE_GLOBAL')\nrequest.add_api_param('category_id', '0')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X GET url + 'aliexpress.category.tree.list?timestamp=1782814491954&app_key=12345678&sign_method=sha256&sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC&access_token=37c66819338b4562e17675b8c5c4dbd0&channel_seller_id=2671514005&only_with_permission=true&channel=AE_GLOBAL&category_id=0'",
      "lang": "CURL"
    }
  ],
  "id": 1147,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_category_tree_list_response\": {\n    \"success\": \"true\",\n    \"aeop_post_category_list\": [\n      {\n        \"features\": {\n          \"AE_FEATURE_UserDefineSalesProperty\": \"ES\",\n          \"AE_FEATURE_CAR_TYPE\": \"car\"\n        },\n        \"names\": {\n          \"ru\": \"Оборудование связи\",\n          \"pt\": \"Equipamentos de comunica??o\",\n          \"in\": \"Peralatan komunikasi\",\n          \"en\": \"Communication Equipment\",\n          \"fr\": \"?quipements de Communication\",\n          \"zh\": \"通信设备\",\n          \"es\": \"Equipos de comunicación\"\n        },\n        \"level\": \"2\",\n        \"id\": \"100001204\",\n        \"isleaf\": \"false\"\n      }\n    ]\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"success\": \"true\",\n  \"aeop_post_category_list\": [\n    {\n      \"features\": {\n        \"AE_FEATURE_UserDefineSalesProperty\": \"ES\",\n        \"AE_FEATURE_CAR_TYPE\": \"car\"\n      },\n      \"names\": {\n        \"ru\": \"Оборудование связи\",\n        \"pt\": \"Equipamentos de comunica??o\",\n        \"in\": \"Peralatan komunikasi\",\n        \"en\": \"Communication Equipment\",\n        \"fr\": \"?quipements de Communication\",\n        \"zh\": \"通信设备\",\n        \"es\": \"Equipos de comunicación\"\n      },\n      \"level\": \"2\",\n      \"id\": \"100001204\",\n      \"isleaf\": \"false\"\n    }\n  ],\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 990,
    "lastModified": "2022-07-28 13:54:10",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 7779,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "get",
        "docId": 990,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Category not found, please input valid category id",
              "code": "42001",
              "data": [],
              "solution": "Please complete the corresponding parameter information which mentatined in the error_msg",
              "id": 1149
            },
            {
              "codeDesc": " param is null",
              "code": "10005",
              "data": [],
              "solution": "param is null",
              "id": 1149
            }
          ],
          "id": 1149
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
          "id": 1148
        },
        "title": "Obtain sub category info under a specific category",
        "path": "aliexpress.category.tree.list",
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
                  "paramName": "aeop_post_category_list",
                  "demo": "{}",
                  "required": true,
                  "paramType": "9",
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
                      "paramName": "features",
                      "demo": "{\"AE_FEATURE_CAR_TYPE\":\"car\",\"AE_FEATURE_UserDefineSalesProperty\":\"ES\"}",
                      "required": true,
                      "paramType": "4",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4138880,
                      "apiId": "303034",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "features",
                      "parentId": 4138879,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.util.Map<java.lang.String, java.lang.String>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"类目特征的map。AE_FEATURE_CAR_TYPE ： 当前类目是否支持车型库API，value为 汽车：\\\"car\\\" 、摩托车：\\\"motor\\\"。AE_FEATURE_UserDefineSalesProperty ：分国家是否支持销售属性自定义，value为对应的国家。\"},{\"en_US\":\"category feature, which contains extra data of current category\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "names",
                      "demo": "{\"ru\":\"Оборудование связи\",\"pt\":\"Equipamentos de comunica??o\",\"in\":\"Peralatan komunikasi\",\"en\":\"Communication Equipment\",\"fr\":\"?quipements de Communication\",\"zh\":\"通信设备\",\"es\":\"Equipos de comunicación\"}",
                      "required": true,
                      "paramType": "4",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4138881,
                      "apiId": "303034",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "names",
                      "parentId": 4138879,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.util.Map<java.lang.String, java.lang.String>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"类目多语言名称\"},{\"en_US\":\"mulit-language name of current category\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "id",
                      "demo": "100001204",
                      "required": true,
                      "paramType": "2",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4138883,
                      "apiId": "303034",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "id",
                      "parentId": 4138879,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "int",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"发布类目ID\"},{\"en_US\":\"category id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "isleaf",
                      "demo": "false",
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4138884,
                      "apiId": "303034",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "isleaf",
                      "parentId": 4138879,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否叶子发布类目\"},{\"en_US\":\"whether is leaf category(you are only allowed to post product under leaf category)\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "level",
                      "demo": "2",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4138885,
                      "apiId": "303034",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "level",
                      "parentId": 4138879,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "int",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"发布类目层级\"},{\"en_US\":\"category level\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4138879,
                  "apiId": "303034",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "aeopPostCategoryList",
                  "parentId": 4138878,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.util.List<com.alibaba.intl.ae.biz.aeop.share.dataobject.category.AeopPostCategoryDTO>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回的子类目信息\"},{\"en_US\":\"sub category info list\"}]"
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
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4138888,
                  "apiId": "303034",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4138878,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求成功\"},{\"en_US\":\"success\"}]"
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
                  "demo": "2671514005",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4138871,
                  "apiId": "303034",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelSellerId",
                  "parentId": 4138869,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"不传默认查询对应的AE的普通账号数据，渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"},{\"en_US\":\"If not passed, the data of the corresponding AE ordinary account will be queried by default. For the channel seller ID (which can be queried in this API: global.seller.relation.query), please use the channel_seller_id\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "only_with_permission",
                  "demo": "true",
                  "required": false,
                  "paramType": "Boolean",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4138873,
                  "apiId": "303034",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "onlyWithPermission",
                  "parentId": 4138869,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否只查询有权限的类目\"},{\"en_US\":\"whether only query categories with permission\"}]"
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
                  "id": 4138874,
                  "apiId": "303034",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channel",
                  "parentId": 4138869,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"},{\"en_US\":\"Channel (can be queried in this API: global.seller.relation.query)\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "category_id",
                  "demo": "0",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4138877,
                  "apiId": "303034",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "categoryId",
                  "parentId": 4138869,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"类目id\"},{\"en_US\":\"category id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.category.tree.list\");\nrequest.setHttpMethod(\"GET\");\nrequest.addApiParameter(\"channel_seller_id\", \"2671514005\");\nrequest.addApiParameter(\"only_with_permission\", \"true\");\nrequest.addApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.addApiParameter(\"category_id\", \"0\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.category.tree.list','GET');\n$request->addApiParam('channel_seller_id','2671514005');\n$request->addApiParam('only_with_permission','true');\n$request->addApiParam('channel','AE_GLOBAL');\n$request->addApiParam('category_id','0');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.category.tree.list\");\nrequest.SetHttpMethod(\"GET\");\nrequest.AddApiParameter(\"channel_seller_id\", \"2671514005\");\nrequest.AddApiParameter(\"only_with_permission\", \"true\");\nrequest.AddApiParameter(\"channel\", \"AE_GLOBAL\");\nrequest.AddApiParameter(\"category_id\", \"0\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.category.tree.list','GET')\nrequest.add_api_parameter(\"channel_seller_id\", \"2671514005\")\nrequest.add_api_parameter(\"only_with_permission\", \"true\")\nrequest.add_api_parameter(\"channel\", \"AE_GLOBAL\")\nrequest.add_api_parameter(\"category_id\", \"0\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.category.tree.list','GET')\nrequest.add_api_param('channel_seller_id', '2671514005')\nrequest.add_api_param('only_with_permission', 'true')\nrequest.add_api_param('channel', 'AE_GLOBAL')\nrequest.add_api_param('category_id', '0')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X GET url + 'aliexpress.category.tree.list?timestamp=1782814491954&app_key=12345678&sign_method=sha256&sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC&access_token=37c66819338b4562e17675b8c5c4dbd0&channel_seller_id=2671514005&only_with_permission=true&channel=AE_GLOBAL&category_id=0'",
                  "lang": "CURL"
                }
              ],
              "id": 1147,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_category_tree_list_response\": {\n    \"success\": \"true\",\n    \"aeop_post_category_list\": [\n      {\n        \"features\": {\n          \"AE_FEATURE_UserDefineSalesProperty\": \"ES\",\n          \"AE_FEATURE_CAR_TYPE\": \"car\"\n        },\n        \"names\": {\n          \"ru\": \"Оборудование связи\",\n          \"pt\": \"Equipamentos de comunica??o\",\n          \"in\": \"Peralatan komunikasi\",\n          \"en\": \"Communication Equipment\",\n          \"fr\": \"?quipements de Communication\",\n          \"zh\": \"通信设备\",\n          \"es\": \"Equipos de comunicación\"\n        },\n        \"level\": \"2\",\n        \"id\": \"100001204\",\n        \"isleaf\": \"false\"\n      }\n    ]\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"success\": \"true\",\n  \"aeop_post_category_list\": [\n    {\n      \"features\": {\n        \"AE_FEATURE_UserDefineSalesProperty\": \"ES\",\n        \"AE_FEATURE_CAR_TYPE\": \"car\"\n      },\n      \"names\": {\n        \"ru\": \"Оборудование связи\",\n        \"pt\": \"Equipamentos de comunica??o\",\n        \"in\": \"Peralatan komunikasi\",\n        \"en\": \"Communication Equipment\",\n        \"fr\": \"?quipements de Communication\",\n        \"zh\": \"通信设备\",\n        \"es\": \"Equipos de comunicación\"\n      },\n      \"level\": \"2\",\n      \"id\": \"100001204\",\n      \"isleaf\": \"false\"\n    }\n  ],\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1147
        },
        "endpointParams": {
          "data": [],
          "id": 1148
        },
        "lastModified": "2022-07-28 13:54:10",
        "parameters": {
          "data": [
            {
              "treeId": 4138871,
              "data": [],
              "children": [],
              "name": "channel_seller_id",
              "id": 1148,
              "type": "Number",
              "required": false,
              "desc": "If not passed, the data of the corresponding AE ordinary account will be queried by default. For the channel seller ID (which can be queried in this API: global.seller.relation.query), please use the channel_seller_id"
            },
            {
              "treeId": 4138873,
              "data": [],
              "children": [],
              "name": "only_with_permission",
              "id": 1148,
              "type": "Boolean",
              "required": false,
              "desc": "whether only query categories with permission"
            },
            {
              "treeId": 4138874,
              "data": [],
              "children": [],
              "name": "channel",
              "id": 1148,
              "type": "String",
              "required": false,
              "desc": "Channel (can be queried in this API: global.seller.relation.query)"
            },
            {
              "treeId": 4138877,
              "data": [],
              "children": [],
              "name": "category_id",
              "id": 1148,
              "type": "Number",
              "required": false,
              "desc": "category id"
            }
          ],
          "id": 1148
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 7779,
        "desc": "Query sub-level category info, set category_id as 0 to get the list of first-level categories.  When only_with_permission = true, only the categories that current seller has permissions will be returned.",
        "outputParameters": {
          "data": [
            {
              "treeId": 4138879,
              "data": [],
              "children": [
                {
                  "treeId": 4138880,
                  "data": [],
                  "children": [],
                  "name": "features",
                  "id": 1150,
                  "type": "Object",
                  "required": true,
                  "desc": "category feature, which contains extra data of current category"
                },
                {
                  "treeId": 4138881,
                  "data": [],
                  "children": [],
                  "name": "names",
                  "id": 1150,
                  "type": "Object",
                  "required": true,
                  "desc": "mulit-language name of current category"
                },
                {
                  "treeId": 4138883,
                  "data": [],
                  "children": [],
                  "name": "id",
                  "id": 1150,
                  "type": "Number",
                  "required": true,
                  "desc": "category id"
                },
                {
                  "treeId": 4138884,
                  "data": [],
                  "children": [],
                  "name": "isleaf",
                  "id": 1150,
                  "type": "Boolean",
                  "required": true,
                  "desc": "whether is leaf category(you are only allowed to post product under leaf category)"
                },
                {
                  "treeId": 4138885,
                  "data": [],
                  "children": [],
                  "name": "level",
                  "id": 1150,
                  "type": "String",
                  "required": false,
                  "desc": "category level"
                }
              ],
              "name": "aeop_post_category_list",
              "id": 1150,
              "type": "Object[]",
              "required": true,
              "desc": "sub category info list"
            },
            {
              "treeId": 4138888,
              "data": [],
              "children": [],
              "name": "success",
              "id": 1150,
              "type": "String",
              "required": true,
              "desc": "success"
            }
          ],
          "id": 1150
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

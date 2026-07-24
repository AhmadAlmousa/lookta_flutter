# AI场景推荐&查询

- Category: AI Suite (21444)
- Path: `/ai/image/background/generation/scene/query`
- Method: `post`
- Doc ID: `1623`
- Latest update: 2024-05-22 11:05:58
- View count at download: 840
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21444&path=%2Fai%2Fimage%2Fbackground%2Fgeneration%2Fscene%2Fquery&methodType=post

## Description

场景图生成能力中预设了大量不同风格的场景，供用户自由选择。通过该API可以推荐或查询预设场景，返回包括场景编号、名称、封面、标签等信息。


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
| productTitle | String | No | 根据传入的商品标题推荐场景。仅支持中文或英文的商品标题。 |
| sceneType | String | No | 根据指定的场景类型查询场景。目前支持4种场景类型的选择。如果不设置，默认查询所有类型的场景。 取值范围： "Indoor"=室内；"Outdoor"=室外；"Atmosphere"=氛围；"Promotion"=营销节点； |
| count | Number | No | 返回的最大场景数量。如果不设置，默认返回查询的所有数量。 取值范围：1-100 |
| imageUrl | String | No | 根据传入的商品图片推荐场景。 |
| categoryType | String | No | 根据指定的商品类目查询场景。目前支持11个商品类别的选择。如果不设置，默认查询所有类目的场景。 取值范围： "General Purpose"=通用；"Consumer Electronics"=消费电子；"Home & Garden"=家居&园艺；"Automobiles, Parts & Accessories"=汽车配件；"Computer & Office"=电脑&办公配件；"Sports & Entertainment"=休闲娱乐；"Fashion"=服饰；"Beauty & Health"=美妆；"Tools"=工具五金；"Toys & Hobbies"=玩具；"Phones & Telecommunications"=手机； |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| resCode | String | Yes | 返回的结果码，其中200代表成功，详细错误码请参考错误码列表。 |
| data | Object | Yes | 返回的JSON结果数据。 modelNum 场景的唯一编号码。 coverUrl 场景对应的封面图。 name 场景名称。 categoryNameList 场景适用的类别标签。一个场景可能会对应多个类别标签。 sceneNameList 场景的类型标签。一个场景可能会对应多个类型标签。 |
| success | Boolean | Yes | 返回的请求状态，代表请求是否成功。 |
| resMessage | String | Yes | 返回的错误信息。 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "/ai/image/background/generation/scene/query_response": {
 "data": {
 "coverUrl": "https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg",
 "modelNum": "atm003",
 "sceneNameList": [
 "Atmosphere",
 "Promotion"
 ],
 "enName": "Vibrant Watercolor",
 "name": "明快水彩",
 "categoryNameList": [
 "Consumer Electronics",
 "Home \u0026 Garden",
 "Automobiles, Parts \u0026 Accessories",
 "Computer \u0026 Office",
 "Sports \u0026 Entertainment",
 "Fashion",
 "Beauty \u0026 Health",
 "Tools",
 "Toys \u0026 Hobbies",
 "Phones \u0026 Telecommunications",
 "General Purpose"
 ]
 },
 "success": "true",
 "resCode": "200",
 "resMessage": "success"
 }
}
- title: default demo example
- responseCode: {
 "code": "0",
 "data": {
 "coverUrl": "https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg",
 "modelNum": "atm003",
 "sceneNameList": [
 "Atmosphere",
 "Promotion"
 ],
 "enName": "Vibrant Watercolor",
 "name": "明快水彩",
 "categoryNameList": [
 "Consumer Electronics",
 "Home \u0026 Garden",
 "Automobiles, Parts \u0026 Accessories",
 "Computer \u0026 Office",
 "Sports \u0026 Entertainment",
 "Fashion",
 "Beauty \u0026 Health",
 "Tools",
 "Toys \u0026 Hobbies",
 "Phones \u0026 Telecommunications",
 "General Purpose"
 ]
 },
 "success": "true",
 "resCode": "200",
 "resMessage": "success",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resCode",
      "demo": "200",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102881,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "code",
      "parentId": 4102880,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回的结果码，其中200代表成功，详细错误码请参考错误码列表。\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "data",
      "demo": "{\"coverUrl\":\"https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg\",\"modelNum\":\"atm003\",\"sceneNameList\":[\"Atmosphere\",\"Promotion\"],\"enName\":\"Vibrant Watercolor\",\"name\":\"明快水彩\",\"categoryNameList\":[\"Consumer Electronics\",\"Home & Garden\",\"Automobiles, Parts & Accessories\",\"Computer & Office\",\"Sports & Entertainment\",\"Fashion\",\"Beauty & Health\",\"Tools\",\"Toys & Hobbies\",\"Phones & Telecommunications\",\"General Purpose\"]}",
      "required": true,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102882,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "data",
      "parentId": 4102880,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Object",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回的JSON结果数据。 modelNum 场景的唯一编号码。 coverUrl 场景对应的封面图。 name 场景名称。 categoryNameList 场景适用的类别标签。一个场景可能会对应多个类别标签。 sceneNameList 场景的类型标签。一个场景可能会对应多个类型标签。\"}]"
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
      "id": 4102883,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4102880,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回的请求状态，代表请求是否成功。\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "resMessage",
      "demo": "success",
      "required": true,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102884,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "message",
      "parentId": 4102880,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回的错误信息。\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "productTitle",
      "demo": "商品标题",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102875,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "productTitle",
      "parentId": 4102874,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"根据传入的商品标题推荐场景。仅支持中文或英文的商品标题。\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "sceneType",
      "demo": "Indoor",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102876,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "sceneType",
      "parentId": 4102874,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"根据指定的场景类型查询场景。目前支持4种场景类型的选择。如果不设置，默认查询所有类型的场景。 取值范围： \\\"Indoor\\\"=室内；\\\"Outdoor\\\"=室外；\\\"Atmosphere\\\"=氛围；\\\"Promotion\\\"=营销节点；\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "count",
      "demo": "1",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102877,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "count",
      "parentId": 4102874,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Integer",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回的最大场景数量。如果不设置，默认返回查询的所有数量。 取值范围：1-100\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "imageUrl",
      "demo": "https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102878,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "imageUrl",
      "parentId": 4102874,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"根据传入的商品图片推荐场景。\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "categoryType",
      "demo": "Beauty & Health",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4102879,
      "apiId": "302179",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "categoryType",
      "parentId": 4102874,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"根据指定的商品类目查询场景。目前支持11个商品类别的选择。如果不设置，默认查询所有类目的场景。 取值范围： \\\"General Purpose\\\"=通用；\\\"Consumer Electronics\\\"=消费电子；\\\"Home & Garden\\\"=家居&园艺；\\\"Automobiles, Parts & Accessories\\\"=汽车配件；\\\"Computer & Office\\\"=电脑&办公配件；\\\"Sports & Entertainment\\\"=休闲娱乐；\\\"Fashion\\\"=服饰；\\\"Beauty & Health\\\"=美妆；\\\"Tools\\\"=工具五金；\\\"Toys & Hobbies\\\"=玩具；\\\"Phones & Telecommunications\\\"=手机；\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/background/generation/scene/query\");\nrequest.addApiParameter(\"productTitle\", \"\\u5546\\u54C1\\u6807\\u9898\");\nrequest.addApiParameter(\"sceneType\", \"Indoor\");\nrequest.addApiParameter(\"count\", \"1\");\nrequest.addApiParameter(\"imageUrl\", \"https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg\");\nrequest.addApiParameter(\"categoryType\", \"Beauty & Health\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/background/generation/scene/query');\n$request->addApiParam('productTitle','\\u5546\\u54C1\\u6807\\u9898');\n$request->addApiParam('sceneType','Indoor');\n$request->addApiParam('count','1');\n$request->addApiParam('imageUrl','https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg');\n$request->addApiParam('categoryType','Beauty & Health');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/background/generation/scene/query\");\nrequest.AddApiParameter(\"productTitle\", \"\\u5546\\u54C1\\u6807\\u9898\");\nrequest.AddApiParameter(\"sceneType\", \"Indoor\");\nrequest.AddApiParameter(\"count\", \"1\");\nrequest.AddApiParameter(\"imageUrl\", \"https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg\");\nrequest.AddApiParameter(\"categoryType\", \"Beauty & Health\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/background/generation/scene/query')\nrequest.add_api_parameter(\"productTitle\", \"\\u5546\\u54C1\\u6807\\u9898\")\nrequest.add_api_parameter(\"sceneType\", \"Indoor\")\nrequest.add_api_parameter(\"count\", \"1\")\nrequest.add_api_parameter(\"imageUrl\", \"https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg\")\nrequest.add_api_parameter(\"categoryType\", \"Beauty & Health\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/background/generation/scene/query')\nrequest.add_api_param('productTitle', '\\u5546\\u54C1\\u6807\\u9898')\nrequest.add_api_param('sceneType', 'Indoor')\nrequest.add_api_param('count', '1')\nrequest.add_api_param('imageUrl', 'https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg')\nrequest.add_api_param('categoryType', 'Beauty & Health')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/ai/image/background/generation/scene/query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814112348' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'productTitle=%E5%95%86%E5%93%81%E6%A0%87%E9%A2%98' \\\n-d 'sceneType=Indoor' \\\n-d 'count=1' \\\n-d 'imageUrl=https%3A%2F%2Fae01.alicdn.com%2Fkf%2FS2d0d88e656384da894b7cfe9c59b0c0du.jpg' \\\n-d 'categoryType=Beauty+%26+Health' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2250,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"/ai/image/background/generation/scene/query_response\": {\n    \"data\": {\n      \"coverUrl\": \"https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg\",\n      \"modelNum\": \"atm003\",\n      \"sceneNameList\": [\n        \"Atmosphere\",\n        \"Promotion\"\n      ],\n      \"enName\": \"Vibrant Watercolor\",\n      \"name\": \"明快水彩\",\n      \"categoryNameList\": [\n        \"Consumer Electronics\",\n        \"Home \\u0026 Garden\",\n        \"Automobiles, Parts \\u0026 Accessories\",\n        \"Computer \\u0026 Office\",\n        \"Sports \\u0026 Entertainment\",\n        \"Fashion\",\n        \"Beauty \\u0026 Health\",\n        \"Tools\",\n        \"Toys \\u0026 Hobbies\",\n        \"Phones \\u0026 Telecommunications\",\n        \"General Purpose\"\n      ]\n    },\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"success\"\n  }\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"coverUrl\": \"https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg\",\n    \"modelNum\": \"atm003\",\n    \"sceneNameList\": [\n      \"Atmosphere\",\n      \"Promotion\"\n    ],\n    \"enName\": \"Vibrant Watercolor\",\n    \"name\": \"明快水彩\",\n    \"categoryNameList\": [\n      \"Consumer Electronics\",\n      \"Home \\u0026 Garden\",\n      \"Automobiles, Parts \\u0026 Accessories\",\n      \"Computer \\u0026 Office\",\n      \"Sports \\u0026 Entertainment\",\n      \"Fashion\",\n      \"Beauty \\u0026 Health\",\n      \"Tools\",\n      \"Toys \\u0026 Hobbies\",\n      \"Phones \\u0026 Telecommunications\",\n      \"General Purpose\"\n    ]\n  },\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1623,
    "lastModified": "2024-05-22 11:05:58",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 840,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "post",
        "docId": 1623,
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
          "id": 2251
        },
        "title": "AI场景推荐&查询",
        "path": "/ai/image/background/generation/scene/query",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resCode",
                  "demo": "200",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102881,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "code",
                  "parentId": 4102880,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回的结果码，其中200代表成功，详细错误码请参考错误码列表。\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "data",
                  "demo": "{\"coverUrl\":\"https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg\",\"modelNum\":\"atm003\",\"sceneNameList\":[\"Atmosphere\",\"Promotion\"],\"enName\":\"Vibrant Watercolor\",\"name\":\"明快水彩\",\"categoryNameList\":[\"Consumer Electronics\",\"Home & Garden\",\"Automobiles, Parts & Accessories\",\"Computer & Office\",\"Sports & Entertainment\",\"Fashion\",\"Beauty & Health\",\"Tools\",\"Toys & Hobbies\",\"Phones & Telecommunications\",\"General Purpose\"]}",
                  "required": true,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102882,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "data",
                  "parentId": 4102880,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Object",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回的JSON结果数据。 modelNum 场景的唯一编号码。 coverUrl 场景对应的封面图。 name 场景名称。 categoryNameList 场景适用的类别标签。一个场景可能会对应多个类别标签。 sceneNameList 场景的类型标签。一个场景可能会对应多个类型标签。\"}]"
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
                  "id": 4102883,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4102880,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回的请求状态，代表请求是否成功。\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "resMessage",
                  "demo": "success",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102884,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "message",
                  "parentId": 4102880,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回的错误信息。\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "productTitle",
                  "demo": "商品标题",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102875,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "productTitle",
                  "parentId": 4102874,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"根据传入的商品标题推荐场景。仅支持中文或英文的商品标题。\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "sceneType",
                  "demo": "Indoor",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102876,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "sceneType",
                  "parentId": 4102874,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"根据指定的场景类型查询场景。目前支持4种场景类型的选择。如果不设置，默认查询所有类型的场景。 取值范围： \\\"Indoor\\\"=室内；\\\"Outdoor\\\"=室外；\\\"Atmosphere\\\"=氛围；\\\"Promotion\\\"=营销节点；\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "count",
                  "demo": "1",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102877,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "count",
                  "parentId": 4102874,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Integer",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回的最大场景数量。如果不设置，默认返回查询的所有数量。 取值范围：1-100\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "imageUrl",
                  "demo": "https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102878,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "imageUrl",
                  "parentId": 4102874,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"根据传入的商品图片推荐场景。\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "categoryType",
                  "demo": "Beauty & Health",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4102879,
                  "apiId": "302179",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "categoryType",
                  "parentId": 4102874,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"根据指定的商品类目查询场景。目前支持11个商品类别的选择。如果不设置，默认查询所有类目的场景。 取值范围： \\\"General Purpose\\\"=通用；\\\"Consumer Electronics\\\"=消费电子；\\\"Home & Garden\\\"=家居&园艺；\\\"Automobiles, Parts & Accessories\\\"=汽车配件；\\\"Computer & Office\\\"=电脑&办公配件；\\\"Sports & Entertainment\\\"=休闲娱乐；\\\"Fashion\\\"=服饰；\\\"Beauty & Health\\\"=美妆；\\\"Tools\\\"=工具五金；\\\"Toys & Hobbies\\\"=玩具；\\\"Phones & Telecommunications\\\"=手机；\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/ai/image/background/generation/scene/query\");\nrequest.addApiParameter(\"productTitle\", \"\\u5546\\u54C1\\u6807\\u9898\");\nrequest.addApiParameter(\"sceneType\", \"Indoor\");\nrequest.addApiParameter(\"count\", \"1\");\nrequest.addApiParameter(\"imageUrl\", \"https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg\");\nrequest.addApiParameter(\"categoryType\", \"Beauty & Health\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/ai/image/background/generation/scene/query');\n$request->addApiParam('productTitle','\\u5546\\u54C1\\u6807\\u9898');\n$request->addApiParam('sceneType','Indoor');\n$request->addApiParam('count','1');\n$request->addApiParam('imageUrl','https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg');\n$request->addApiParam('categoryType','Beauty & Health');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/ai/image/background/generation/scene/query\");\nrequest.AddApiParameter(\"productTitle\", \"\\u5546\\u54C1\\u6807\\u9898\");\nrequest.AddApiParameter(\"sceneType\", \"Indoor\");\nrequest.AddApiParameter(\"count\", \"1\");\nrequest.AddApiParameter(\"imageUrl\", \"https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg\");\nrequest.AddApiParameter(\"categoryType\", \"Beauty & Health\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/ai/image/background/generation/scene/query')\nrequest.add_api_parameter(\"productTitle\", \"\\u5546\\u54C1\\u6807\\u9898\")\nrequest.add_api_parameter(\"sceneType\", \"Indoor\")\nrequest.add_api_parameter(\"count\", \"1\")\nrequest.add_api_parameter(\"imageUrl\", \"https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg\")\nrequest.add_api_parameter(\"categoryType\", \"Beauty & Health\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/ai/image/background/generation/scene/query')\nrequest.add_api_param('productTitle', '\\u5546\\u54C1\\u6807\\u9898')\nrequest.add_api_param('sceneType', 'Indoor')\nrequest.add_api_param('count', '1')\nrequest.add_api_param('imageUrl', 'https://ae01.alicdn.com/kf/S2d0d88e656384da894b7cfe9c59b0c0du.jpg')\nrequest.add_api_param('categoryType', 'Beauty & Health')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/ai/image/background/generation/scene/query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814112348' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'productTitle=%E5%95%86%E5%93%81%E6%A0%87%E9%A2%98' \\\n-d 'sceneType=Indoor' \\\n-d 'count=1' \\\n-d 'imageUrl=https%3A%2F%2Fae01.alicdn.com%2Fkf%2FS2d0d88e656384da894b7cfe9c59b0c0du.jpg' \\\n-d 'categoryType=Beauty+%26+Health' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2250,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"/ai/image/background/generation/scene/query_response\": {\n    \"data\": {\n      \"coverUrl\": \"https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg\",\n      \"modelNum\": \"atm003\",\n      \"sceneNameList\": [\n        \"Atmosphere\",\n        \"Promotion\"\n      ],\n      \"enName\": \"Vibrant Watercolor\",\n      \"name\": \"明快水彩\",\n      \"categoryNameList\": [\n        \"Consumer Electronics\",\n        \"Home \\u0026 Garden\",\n        \"Automobiles, Parts \\u0026 Accessories\",\n        \"Computer \\u0026 Office\",\n        \"Sports \\u0026 Entertainment\",\n        \"Fashion\",\n        \"Beauty \\u0026 Health\",\n        \"Tools\",\n        \"Toys \\u0026 Hobbies\",\n        \"Phones \\u0026 Telecommunications\",\n        \"General Purpose\"\n      ]\n    },\n    \"success\": \"true\",\n    \"resCode\": \"200\",\n    \"resMessage\": \"success\"\n  }\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"data\": {\n    \"coverUrl\": \"https://aigccdn.alibabadesign.com/cover/bgmodel/7aae44f8281e4039b54d9693fd2abe8f.jpg\",\n    \"modelNum\": \"atm003\",\n    \"sceneNameList\": [\n      \"Atmosphere\",\n      \"Promotion\"\n    ],\n    \"enName\": \"Vibrant Watercolor\",\n    \"name\": \"明快水彩\",\n    \"categoryNameList\": [\n      \"Consumer Electronics\",\n      \"Home \\u0026 Garden\",\n      \"Automobiles, Parts \\u0026 Accessories\",\n      \"Computer \\u0026 Office\",\n      \"Sports \\u0026 Entertainment\",\n      \"Fashion\",\n      \"Beauty \\u0026 Health\",\n      \"Tools\",\n      \"Toys \\u0026 Hobbies\",\n      \"Phones \\u0026 Telecommunications\",\n      \"General Purpose\"\n    ]\n  },\n  \"success\": \"true\",\n  \"resCode\": \"200\",\n  \"resMessage\": \"success\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2250
        },
        "endpointParams": {
          "data": [],
          "id": 2251
        },
        "lastModified": "2024-05-22 11:05:58",
        "parameters": {
          "data": [
            {
              "treeId": 4102875,
              "data": [],
              "children": [],
              "name": "productTitle",
              "id": 2251,
              "type": "String",
              "required": false,
              "desc": "根据传入的商品标题推荐场景。仅支持中文或英文的商品标题。"
            },
            {
              "treeId": 4102876,
              "data": [],
              "children": [],
              "name": "sceneType",
              "id": 2251,
              "type": "String",
              "required": false,
              "desc": "根据指定的场景类型查询场景。目前支持4种场景类型的选择。如果不设置，默认查询所有类型的场景。 取值范围： \"Indoor\"=室内；\"Outdoor\"=室外；\"Atmosphere\"=氛围；\"Promotion\"=营销节点；"
            },
            {
              "treeId": 4102877,
              "data": [],
              "children": [],
              "name": "count",
              "id": 2251,
              "type": "Number",
              "required": false,
              "desc": "返回的最大场景数量。如果不设置，默认返回查询的所有数量。 取值范围：1-100"
            },
            {
              "treeId": 4102878,
              "data": [],
              "children": [],
              "name": "imageUrl",
              "id": 2251,
              "type": "String",
              "required": false,
              "desc": "根据传入的商品图片推荐场景。"
            },
            {
              "treeId": 4102879,
              "data": [],
              "children": [],
              "name": "categoryType",
              "id": 2251,
              "type": "String",
              "required": false,
              "desc": "根据指定的商品类目查询场景。目前支持11个商品类别的选择。如果不设置，默认查询所有类目的场景。 取值范围： \"General Purpose\"=通用；\"Consumer Electronics\"=消费电子；\"Home & Garden\"=家居&园艺；\"Automobiles, Parts & Accessories\"=汽车配件；\"Computer & Office\"=电脑&办公配件；\"Sports & Entertainment\"=休闲娱乐；\"Fashion\"=服饰；\"Beauty & Health\"=美妆；\"Tools\"=工具五金；\"Toys & Hobbies\"=玩具；\"Phones & Telecommunications\"=手机；"
            }
          ],
          "id": 2251
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 840,
        "desc": "场景图生成能力中预设了大量不同风格的场景，供用户自由选择。通过该API可以推荐或查询预设场景，返回包括场景编号、名称、封面、标签等信息。",
        "outputParameters": {
          "data": [
            {
              "treeId": 4102881,
              "data": [],
              "children": [],
              "name": "resCode",
              "id": 2253,
              "type": "String",
              "required": true,
              "desc": "返回的结果码，其中200代表成功，详细错误码请参考错误码列表。"
            },
            {
              "treeId": 4102882,
              "data": [],
              "children": [],
              "name": "data",
              "id": 2253,
              "type": "Object",
              "required": true,
              "desc": "返回的JSON结果数据。 modelNum 场景的唯一编号码。 coverUrl 场景对应的封面图。 name 场景名称。 categoryNameList 场景适用的类别标签。一个场景可能会对应多个类别标签。 sceneNameList 场景的类型标签。一个场景可能会对应多个类型标签。"
            },
            {
              "treeId": 4102883,
              "data": [],
              "children": [],
              "name": "success",
              "id": 2253,
              "type": "Boolean",
              "required": true,
              "desc": "返回的请求状态，代表请求是否成功。"
            },
            {
              "treeId": 4102884,
              "data": [],
              "children": [],
              "name": "resMessage",
              "id": 2253,
              "type": "String",
              "required": true,
              "desc": "返回的错误信息。"
            }
          ],
          "id": 2253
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

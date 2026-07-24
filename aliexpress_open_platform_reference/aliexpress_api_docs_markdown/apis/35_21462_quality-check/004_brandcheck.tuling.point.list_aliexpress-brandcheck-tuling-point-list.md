# brandcheck.tuling.point.list

- Category: quality-check (21462)
- Path: `/aliexpress/brandcheck/tuling/point/list`
- Method: `hsf`
- Doc ID: `1982`
- Latest update: 2025-10-09 14:02:51
- View count at download: 558
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21462&path=%2Faliexpress%2Fbrandcheck%2Ftuling%2Fpoint%2Flist&methodType=hsf

## Description

brandcheck.tuling.point.list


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
| tulingApiKey | String | Yes | 图灵serectKey |
| tulingApiSecret | String | Yes | 图灵serecctValue |
| categoryId | Number | Yes | 图灵类目id |
| name | String | Yes | 名称 |
| skuName | String | Yes | 商品名 |
| skuImage | String | No | sku图片 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| points | Object | No | 鉴定点位 |
| errMsg | String | No | 错误信息 |
| errCode | Number | No | 错误码 |


## Error Codes

_None documented._


## Examples

### Example 1
- title: default demo example
- responseCode: {
 "code": "0",
 "errCode": "0",
 "errMsg": "\"\"",
 "request_id": "0ba2887315178178017221014",
 "points": {}
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "2",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "points",
      "demo": "[]",
      "required": false,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171692,
      "apiId": "303593",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "points",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "鉴定点位"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "errMsg",
      "demo": "\"\"",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171693,
      "apiId": "303593",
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
      "id": 4171694,
      "apiId": "303593",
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
      "id": 4171686,
      "apiId": "303593",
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
      "id": 4171687,
      "apiId": "303593",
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
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "categoryId",
      "demo": "88",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171688,
      "apiId": "303593",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "category_id",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "图灵类目id"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "name",
      "demo": "NIKE",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171689,
      "apiId": "303593",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "name",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "名称"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "skuName",
      "demo": "Nike\u0001Sportswear\u0001男⼦运动背包\u0001⿊⾊\u000118L容 量",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171690,
      "apiId": "303593",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "sku_name",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "商品名"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "skuImage",
      "demo": "https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4171691,
      "apiId": "303593",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "sku_image_ url",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "sku图片"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/brandcheck/tuling/point/list\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.addApiParameter(\"categoryId\", \"88\");\nrequest.addApiParameter(\"name\", \"NIKE\");\nrequest.addApiParameter(\"skuName\", \"Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF\");\nrequest.addApiParameter(\"skuImage\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/brandcheck/tuling/point/list');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\n$request->addApiParam('categoryId','88');\n$request->addApiParam('name','NIKE');\n$request->addApiParam('skuName','Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF');\n$request->addApiParam('skuImage','https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/brandcheck/tuling/point/list\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.AddApiParameter(\"categoryId\", \"88\");\nrequest.AddApiParameter(\"name\", \"NIKE\");\nrequest.AddApiParameter(\"skuName\", \"Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF\");\nrequest.AddApiParameter(\"skuImage\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/brandcheck/tuling/point/list')\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nrequest.add_api_parameter(\"categoryId\", \"88\")\nrequest.add_api_parameter(\"name\", \"NIKE\")\nrequest.add_api_parameter(\"skuName\", \"Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF\")\nrequest.add_api_parameter(\"skuImage\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/brandcheck/tuling/point/list')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nrequest.add_api_param('categoryId', '88')\nrequest.add_api_param('name', 'NIKE')\nrequest.add_api_param('skuName', 'Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF')\nrequest.add_api_param('skuImage', 'https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/aliexpress/brandcheck/tuling/point/list' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814689131' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n-d 'categoryId=88' \\\n-d 'name=NIKE' \\\n-d 'skuName=Nike%01Sportswear%01%E7%94%B7%E2%BC%A6%E8%BF%90%E5%8A%A8%E8%83%8C%E5%8C%85%01%E2%BF%8A%E2%BE%8A%0118L%E5%AE%B9+%E9%87%8F' \\\n-d 'skuImage=https%3A%2F%2Fae-pic-a1.aliexpress-media.com%2Fkf%2FS0785e3a568e140ed8b34c970c5d63e49U.jpg' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2886,
  "complexResponseCode": "",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"\\\"\\\"\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"points\": {}\n}"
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
    "id": 1982,
    "lastModified": "2025-10-09 14:02:51",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 558,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "hsf",
        "docId": 1982,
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
          "id": 2887
        },
        "title": "brandcheck.tuling.point.list",
        "path": "/aliexpress/brandcheck/tuling/point/list",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "2",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "points",
                  "demo": "[]",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171692,
                  "apiId": "303593",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "points",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "鉴定点位"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "errMsg",
                  "demo": "\"\"",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171693,
                  "apiId": "303593",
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
                  "id": 4171694,
                  "apiId": "303593",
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
                  "id": 4171686,
                  "apiId": "303593",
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
                  "id": 4171687,
                  "apiId": "303593",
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
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "categoryId",
                  "demo": "88",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171688,
                  "apiId": "303593",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "category_id",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "图灵类目id"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "name",
                  "demo": "NIKE",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171689,
                  "apiId": "303593",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "name",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "名称"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "skuName",
                  "demo": "Nike\u0001Sportswear\u0001男⼦运动背包\u0001⿊⾊\u000118L容 量",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171690,
                  "apiId": "303593",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "sku_name",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "商品名"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "skuImage",
                  "demo": "https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4171691,
                  "apiId": "303593",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "sku_image_ url",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "sku图片"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/brandcheck/tuling/point/list\");\nrequest.addApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.addApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.addApiParameter(\"categoryId\", \"88\");\nrequest.addApiParameter(\"name\", \"NIKE\");\nrequest.addApiParameter(\"skuName\", \"Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF\");\nrequest.addApiParameter(\"skuImage\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.execute(request, Protocol.GOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/brandcheck/tuling/point/list');\n$request->addApiParam('tulingApiKey','f156d04e81fcbf80ce80bf1e50e029a5');\n$request->addApiParam('tulingApiSecret','496c0a70fcc140184f66e3eeb8ac74c5');\n$request->addApiParam('categoryId','88');\n$request->addApiParam('name','NIKE');\n$request->addApiParam('skuName','Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF');\n$request->addApiParam('skuImage','https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/brandcheck/tuling/point/list\");\nrequest.AddApiParameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\");\nrequest.AddApiParameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\");\nrequest.AddApiParameter(\"categoryId\", \"88\");\nrequest.AddApiParameter(\"name\", \"NIKE\");\nrequest.AddApiParameter(\"skuName\", \"Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF\");\nrequest.AddApiParameter(\"skuImage\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/brandcheck/tuling/point/list')\nrequest.add_api_parameter(\"tulingApiKey\", \"f156d04e81fcbf80ce80bf1e50e029a5\")\nrequest.add_api_parameter(\"tulingApiSecret\", \"496c0a70fcc140184f66e3eeb8ac74c5\")\nrequest.add_api_parameter(\"categoryId\", \"88\")\nrequest.add_api_parameter(\"name\", \"NIKE\")\nrequest.add_api_parameter(\"skuName\", \"Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF\")\nrequest.add_api_parameter(\"skuImage\", \"https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/brandcheck/tuling/point/list')\nrequest.add_api_param('tulingApiKey', 'f156d04e81fcbf80ce80bf1e50e029a5')\nrequest.add_api_param('tulingApiSecret', '496c0a70fcc140184f66e3eeb8ac74c5')\nrequest.add_api_param('categoryId', '88')\nrequest.add_api_param('name', 'NIKE')\nrequest.add_api_param('skuName', 'Nike\\u0001Sportswear\\u0001\\u7537\\u2F26\\u8FD0\\u52A8\\u80CC\\u5305\\u0001\\u2FCA\\u2F8A\\u000118L\\u5BB9 \\u91CF')\nrequest.add_api_param('skuImage', 'https://ae-pic-a1.aliexpress-media.com/kf/S0785e3a568e140ed8b34c970c5d63e49U.jpg')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/aliexpress/brandcheck/tuling/point/list' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814689131' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tulingApiKey=f156d04e81fcbf80ce80bf1e50e029a5' \\\n-d 'tulingApiSecret=496c0a70fcc140184f66e3eeb8ac74c5' \\\n-d 'categoryId=88' \\\n-d 'name=NIKE' \\\n-d 'skuName=Nike%01Sportswear%01%E7%94%B7%E2%BC%A6%E8%BF%90%E5%8A%A8%E8%83%8C%E5%8C%85%01%E2%BF%8A%E2%BE%8A%0118L%E5%AE%B9+%E9%87%8F' \\\n-d 'skuImage=https%3A%2F%2Fae-pic-a1.aliexpress-media.com%2Fkf%2FS0785e3a568e140ed8b34c970c5d63e49U.jpg' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2886,
              "complexResponseCode": "",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"errCode\": \"0\",\n  \"errMsg\": \"\\\"\\\"\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"points\": {}\n}"
            }
          ],
          "id": 2886
        },
        "endpointParams": {
          "data": [],
          "id": 2887
        },
        "lastModified": "2025-10-09 14:02:51",
        "parameters": {
          "data": [
            {
              "treeId": 4171686,
              "data": [],
              "children": [],
              "name": "tulingApiKey",
              "id": 2887,
              "type": "String",
              "required": true,
              "desc": "图灵serectKey"
            },
            {
              "treeId": 4171687,
              "data": [],
              "children": [],
              "name": "tulingApiSecret",
              "id": 2887,
              "type": "String",
              "required": true,
              "desc": "图灵serecctValue"
            },
            {
              "treeId": 4171688,
              "data": [],
              "children": [],
              "name": "categoryId",
              "id": 2887,
              "type": "Number",
              "required": true,
              "desc": "图灵类目id"
            },
            {
              "treeId": 4171689,
              "data": [],
              "children": [],
              "name": "name",
              "id": 2887,
              "type": "String",
              "required": true,
              "desc": "名称"
            },
            {
              "treeId": 4171690,
              "data": [],
              "children": [],
              "name": "skuName",
              "id": 2887,
              "type": "String",
              "required": true,
              "desc": "商品名"
            },
            {
              "treeId": 4171691,
              "data": [],
              "children": [],
              "name": "skuImage",
              "id": 2887,
              "type": "String",
              "required": false,
              "desc": "sku图片"
            }
          ],
          "id": 2887
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 558,
        "desc": "brandcheck.tuling.point.list",
        "outputParameters": {
          "data": [
            {
              "treeId": 4171692,
              "data": [],
              "children": [],
              "name": "points",
              "id": 2889,
              "type": "Object",
              "required": false,
              "desc": "鉴定点位"
            },
            {
              "treeId": 4171693,
              "data": [],
              "children": [],
              "name": "errMsg",
              "id": 2889,
              "type": "String",
              "required": false,
              "desc": "错误信息"
            },
            {
              "treeId": 4171694,
              "data": [],
              "children": [],
              "name": "errCode",
              "id": 2889,
              "type": "Number",
              "required": false,
              "desc": "错误码"
            }
          ],
          "id": 2889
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

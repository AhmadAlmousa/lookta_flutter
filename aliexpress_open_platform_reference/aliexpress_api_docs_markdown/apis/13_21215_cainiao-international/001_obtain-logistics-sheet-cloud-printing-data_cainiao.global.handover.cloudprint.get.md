# Obtain logistics sheet cloud printing data

- Category: Cainiao International (21215)
- Path: `cainiao.global.handover.cloudprint.get`
- Method: `GET/POST`
- Doc ID: `928`
- Latest update: 2022-06-07 14:53:50
- View count at download: 3702
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21215&path=cainiao.global.handover.cloudprint.get&methodType=GET%2FPOST

## Description

Obtain logistics sheet cloud printing data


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
| tracking_number | String | Yes | package tracking number |
| order_code | String | Yes | package logistics LP number |
| user_info | Object | No | user information |
| &nbsp;&nbsp;&nbsp;top_user_key | String | No | the only key for each seller |
| client | String | Yes | ISV Name, ISV: ISV English or Pinyin Name, Merchant ERP: Seller - Merchant English or Pinyin Name |
| locale | String | No | muti language |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | result |
| &nbsp;&nbsp;&nbsp;success | Boolean | No | whether it is success or not |
| &nbsp;&nbsp;&nbsp;error_code | String | No | error code |
| &nbsp;&nbsp;&nbsp;error_msg | String | No | error message |
| &nbsp;&nbsp;&nbsp;data | Object | No | data |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;print_data | String | No | logistics sheet cloud printing data |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;print_data_md5 | String | No | MD5 encrypted string for logistics sheet cloud printing data |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "cainiao_global_handover_cloudprint_get_response": {
 "result": {
 "error_msg": "系统异常",
 "data": {
 "print_data": "\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj\u003d\"",
 "print_data_md5": "D4E9238FFDAE0BD63A4A10440EB36913"
 },
 "success": "true",
 "error_code": "P-088-0000-00-99-000"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "系统异常",
 "data": {
 "print_data": "\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj\u003d\"",
 "print_data_md5": "D4E9238FFDAE0BD63A4A10440EB36913"
 },
 "success": "true",
 "error_code": "P-088-0000-00-99-000"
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
      "demo": "result",
      "required": false,
      "paramType": "4",
      "mappingValue": "result",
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
          "required": false,
          "paramType": "3",
          "mappingValue": "result->success",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4051147,
          "apiId": "301178",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4051146,
          "dataSecurityLevel": "s1",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"请求处理是否成功\"},{\"en_US\":\"whether it is success or not\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "P-088-0000-00-99-000",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->error_code",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4051148,
          "apiId": "301178",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4051146,
          "dataSecurityLevel": "s1",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"异常码\"},{\"en_US\":\"error code\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "系统异常",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->error_msg",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4051149,
          "apiId": "301178",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4051146,
          "dataSecurityLevel": "s1",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"},{\"en_US\":\"error message\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "data",
          "required": false,
          "paramType": "4",
          "mappingValue": "result->data",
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
              "paramName": "print_data",
              "demo": "\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj=\"",
              "required": false,
              "paramType": "1",
              "mappingValue": "result->data->print_data",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4051151,
              "apiId": "301178",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "printData",
              "parentId": 4051150,
              "dataSecurityLevel": "s1",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"面单云打印数据\"},{\"en_US\":\"logistics sheet cloud printing data\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "print_data_md5",
              "demo": "D4E9238FFDAE0BD63A4A10440EB36913",
              "required": false,
              "paramType": "1",
              "mappingValue": "result->data->print_data_md5",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4051152,
              "apiId": "301178",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "printDataMd5",
              "parentId": 4051150,
              "dataSecurityLevel": "s1",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"面单云打印数据MD5加密串\"},{\"en_US\":\"MD5 encrypted string for logistics sheet cloud printing data\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4051150,
          "apiId": "301178",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4051146,
          "dataSecurityLevel": "s1",
          "serviceParamPath": "com.cainiao.global.pms.response.CloudPrintDataGetResponse",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"响应数据\"},{\"en_US\":\"data\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4051146,
      "apiId": "301178",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "s1",
      "serviceParamPath": "com.cainiao.global.pms.service.dto.HsfResult<com.cainiao.global.pms.response.CloudPrintDataGetResponse>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求结果\"},{\"en_US\":\"result\"}]"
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
      "paramName": "tracking_number",
      "demo": "CNxxxHK",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4051138,
      "apiId": "301178",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "trackingNumber",
      "parentId": 4051137,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"大包运单号\"},{\"en_US\":\"package tracking number\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "order_code",
      "demo": "LP0001",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4051139,
      "apiId": "301178",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "orderCode",
      "parentId": 4051137,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"大包物流单LP号\"},{\"en_US\":\"package logistics LP number\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "user_info",
      "demo": "user_info",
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
          "maxSize": "16",
          "paramName": "top_user_key",
          "demo": "123",
          "required": false,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4051143,
          "apiId": "301178",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "Max Size:16",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "topUserKey",
          "parentId": 4051140,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"每个商家在ISV系统的唯一标识，一般为商家ISV账号的id\"},{\"en_US\":\"the only key for each seller\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4051140,
      "apiId": "301178",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "userInfo",
      "parentId": 4051137,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.cainiao.global.pms.model.UserInfoDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"用户信息\"},{\"en_US\":\"user information\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "client",
      "demo": "xxx",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4051144,
      "apiId": "301178",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "client",
      "parentId": 4051137,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"ISV名称，ISV：ISV-ISV英文或拼音名称、商家ERP：SELLER-商家英文或拼音名称\"},{\"en_US\":\"ISV Name, ISV: ISV English or Pinyin Name, Merchant ERP: Seller - Merchant English or Pinyin Name\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "locale",
      "demo": "zh_CN",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4051145,
      "apiId": "301178",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "locale",
      "parentId": 4051137,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"多语言\"},{\"en_US\":\"muti language\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"cainiao.global.handover.cloudprint.get\");\nrequest.addApiParameter(\"tracking_number\", \"CNxxxHK\");\nrequest.addApiParameter(\"order_code\", \"LP0001\");\nrequest.addApiParameter(\"user_info\", \"{\\\"top_user_key\\\":\\\"123\\\"}\");\nrequest.addApiParameter(\"client\", \"xxx\");\nrequest.addApiParameter(\"locale\", \"zh_CN\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('cainiao.global.handover.cloudprint.get');\n$request->addApiParam('tracking_number','CNxxxHK');\n$request->addApiParam('order_code','LP0001');\n$request->addApiParam('user_info','{\\\"top_user_key\\\":\\\"123\\\"}');\n$request->addApiParam('client','xxx');\n$request->addApiParam('locale','zh_CN');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"cainiao.global.handover.cloudprint.get\");\nrequest.AddApiParameter(\"tracking_number\", \"CNxxxHK\");\nrequest.AddApiParameter(\"order_code\", \"LP0001\");\nrequest.AddApiParameter(\"user_info\", \"{\\\"top_user_key\\\":\\\"123\\\"}\");\nrequest.AddApiParameter(\"client\", \"xxx\");\nrequest.AddApiParameter(\"locale\", \"zh_CN\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('cainiao.global.handover.cloudprint.get')\nrequest.add_api_parameter(\"tracking_number\", \"CNxxxHK\")\nrequest.add_api_parameter(\"order_code\", \"LP0001\")\nrequest.add_api_parameter(\"user_info\", \"{\\\"top_user_key\\\":\\\"123\\\"}\")\nrequest.add_api_parameter(\"client\", \"xxx\")\nrequest.add_api_parameter(\"locale\", \"zh_CN\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('cainiao.global.handover.cloudprint.get')\nrequest.add_api_param('tracking_number', 'CNxxxHK')\nrequest.add_api_param('order_code', 'LP0001')\nrequest.add_api_param('user_info', '{\\\"top_user_key\\\":\\\"123\\\"}')\nrequest.add_api_param('client', 'xxx')\nrequest.add_api_param('locale', 'zh_CN')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'cainiao.global.handover.cloudprint.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814208555' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tracking_number=CNxxxHK' \\\n-d 'order_code=LP0001' \\\n-d 'user_info=%7B%22top_user_key%22%3A%22123%22%7D' \\\n-d 'client=xxx' \\\n-d 'locale=zh_CN' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1027,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"cainiao_global_handover_cloudprint_get_response\": {\n    \"result\": {\n      \"error_msg\": \"系统异常\",\n      \"data\": {\n        \"print_data\": \"\\\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj\\u003d\\\"\",\n        \"print_data_md5\": \"D4E9238FFDAE0BD63A4A10440EB36913\"\n      },\n      \"success\": \"true\",\n      \"error_code\": \"P-088-0000-00-99-000\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"系统异常\",\n    \"data\": {\n      \"print_data\": \"\\\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj\\u003d\\\"\",\n      \"print_data_md5\": \"D4E9238FFDAE0BD63A4A10440EB36913\"\n    },\n    \"success\": \"true\",\n    \"error_code\": \"P-088-0000-00-99-000\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 928,
    "lastModified": "2022-06-07 14:53:50",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 3702,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 928,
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
          "id": 1028
        },
        "title": "Obtain logistics sheet cloud printing data",
        "path": "cainiao.global.handover.cloudprint.get",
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
                  "demo": "result",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "result",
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
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "result->success",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4051147,
                      "apiId": "301178",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4051146,
                      "dataSecurityLevel": "s1",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"请求处理是否成功\"},{\"en_US\":\"whether it is success or not\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "P-088-0000-00-99-000",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->error_code",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4051148,
                      "apiId": "301178",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4051146,
                      "dataSecurityLevel": "s1",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"异常码\"},{\"en_US\":\"error code\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "系统异常",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->error_msg",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4051149,
                      "apiId": "301178",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4051146,
                      "dataSecurityLevel": "s1",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"},{\"en_US\":\"error message\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "data",
                      "required": false,
                      "paramType": "4",
                      "mappingValue": "result->data",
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
                          "paramName": "print_data",
                          "demo": "\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj=\"",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "result->data->print_data",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4051151,
                          "apiId": "301178",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "printData",
                          "parentId": 4051150,
                          "dataSecurityLevel": "s1",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"面单云打印数据\"},{\"en_US\":\"logistics sheet cloud printing data\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "print_data_md5",
                          "demo": "D4E9238FFDAE0BD63A4A10440EB36913",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "result->data->print_data_md5",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4051152,
                          "apiId": "301178",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "printDataMd5",
                          "parentId": 4051150,
                          "dataSecurityLevel": "s1",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"面单云打印数据MD5加密串\"},{\"en_US\":\"MD5 encrypted string for logistics sheet cloud printing data\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4051150,
                      "apiId": "301178",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4051146,
                      "dataSecurityLevel": "s1",
                      "serviceParamPath": "com.cainiao.global.pms.response.CloudPrintDataGetResponse",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"响应数据\"},{\"en_US\":\"data\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4051146,
                  "apiId": "301178",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "s1",
                  "serviceParamPath": "com.cainiao.global.pms.service.dto.HsfResult<com.cainiao.global.pms.response.CloudPrintDataGetResponse>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求结果\"},{\"en_US\":\"result\"}]"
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
                  "paramName": "tracking_number",
                  "demo": "CNxxxHK",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4051138,
                  "apiId": "301178",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "trackingNumber",
                  "parentId": 4051137,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"大包运单号\"},{\"en_US\":\"package tracking number\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "order_code",
                  "demo": "LP0001",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4051139,
                  "apiId": "301178",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "orderCode",
                  "parentId": 4051137,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"大包物流单LP号\"},{\"en_US\":\"package logistics LP number\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "user_info",
                  "demo": "user_info",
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
                      "maxSize": "16",
                      "paramName": "top_user_key",
                      "demo": "123",
                      "required": false,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4051143,
                      "apiId": "301178",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "Max Size:16",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "topUserKey",
                      "parentId": 4051140,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"每个商家在ISV系统的唯一标识，一般为商家ISV账号的id\"},{\"en_US\":\"the only key for each seller\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4051140,
                  "apiId": "301178",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "userInfo",
                  "parentId": 4051137,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.cainiao.global.pms.model.UserInfoDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"用户信息\"},{\"en_US\":\"user information\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "client",
                  "demo": "xxx",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4051144,
                  "apiId": "301178",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "client",
                  "parentId": 4051137,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"ISV名称，ISV：ISV-ISV英文或拼音名称、商家ERP：SELLER-商家英文或拼音名称\"},{\"en_US\":\"ISV Name, ISV: ISV English or Pinyin Name, Merchant ERP: Seller - Merchant English or Pinyin Name\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "locale",
                  "demo": "zh_CN",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4051145,
                  "apiId": "301178",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "locale",
                  "parentId": 4051137,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"多语言\"},{\"en_US\":\"muti language\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"cainiao.global.handover.cloudprint.get\");\nrequest.addApiParameter(\"tracking_number\", \"CNxxxHK\");\nrequest.addApiParameter(\"order_code\", \"LP0001\");\nrequest.addApiParameter(\"user_info\", \"{\\\"top_user_key\\\":\\\"123\\\"}\");\nrequest.addApiParameter(\"client\", \"xxx\");\nrequest.addApiParameter(\"locale\", \"zh_CN\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('cainiao.global.handover.cloudprint.get');\n$request->addApiParam('tracking_number','CNxxxHK');\n$request->addApiParam('order_code','LP0001');\n$request->addApiParam('user_info','{\\\"top_user_key\\\":\\\"123\\\"}');\n$request->addApiParam('client','xxx');\n$request->addApiParam('locale','zh_CN');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"cainiao.global.handover.cloudprint.get\");\nrequest.AddApiParameter(\"tracking_number\", \"CNxxxHK\");\nrequest.AddApiParameter(\"order_code\", \"LP0001\");\nrequest.AddApiParameter(\"user_info\", \"{\\\"top_user_key\\\":\\\"123\\\"}\");\nrequest.AddApiParameter(\"client\", \"xxx\");\nrequest.AddApiParameter(\"locale\", \"zh_CN\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('cainiao.global.handover.cloudprint.get')\nrequest.add_api_parameter(\"tracking_number\", \"CNxxxHK\")\nrequest.add_api_parameter(\"order_code\", \"LP0001\")\nrequest.add_api_parameter(\"user_info\", \"{\\\"top_user_key\\\":\\\"123\\\"}\")\nrequest.add_api_parameter(\"client\", \"xxx\")\nrequest.add_api_parameter(\"locale\", \"zh_CN\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('cainiao.global.handover.cloudprint.get')\nrequest.add_api_param('tracking_number', 'CNxxxHK')\nrequest.add_api_param('order_code', 'LP0001')\nrequest.add_api_param('user_info', '{\\\"top_user_key\\\":\\\"123\\\"}')\nrequest.add_api_param('client', 'xxx')\nrequest.add_api_param('locale', 'zh_CN')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'cainiao.global.handover.cloudprint.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814208555' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'tracking_number=CNxxxHK' \\\n-d 'order_code=LP0001' \\\n-d 'user_info=%7B%22top_user_key%22%3A%22123%22%7D' \\\n-d 'client=xxx' \\\n-d 'locale=zh_CN' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1027,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"cainiao_global_handover_cloudprint_get_response\": {\n    \"result\": {\n      \"error_msg\": \"系统异常\",\n      \"data\": {\n        \"print_data\": \"\\\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj\\u003d\\\"\",\n        \"print_data_md5\": \"D4E9238FFDAE0BD63A4A10440EB36913\"\n      },\n      \"success\": \"true\",\n      \"error_code\": \"P-088-0000-00-99-000\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"系统异常\",\n    \"data\": {\n      \"print_data\": \"\\\"AES:rU904rj6UH2oqfSUb43+Z+XlOkZaULeerkScS5xbmfhInnRj\\u003d\\\"\",\n      \"print_data_md5\": \"D4E9238FFDAE0BD63A4A10440EB36913\"\n    },\n    \"success\": \"true\",\n    \"error_code\": \"P-088-0000-00-99-000\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1027
        },
        "endpointParams": {
          "data": [],
          "id": 1028
        },
        "lastModified": "2022-06-07 14:53:50",
        "parameters": {
          "data": [
            {
              "treeId": 4051138,
              "data": [],
              "children": [],
              "name": "tracking_number",
              "id": 1028,
              "type": "String",
              "required": true,
              "desc": "package tracking number"
            },
            {
              "treeId": 4051139,
              "data": [],
              "children": [],
              "name": "order_code",
              "id": 1028,
              "type": "String",
              "required": true,
              "desc": "package logistics LP number"
            },
            {
              "treeId": 4051140,
              "data": [],
              "children": [
                {
                  "treeId": 4051143,
                  "data": [],
                  "children": [],
                  "name": "top_user_key",
                  "id": 1028,
                  "type": "String",
                  "required": false,
                  "desc": "the only key for each seller"
                }
              ],
              "name": "user_info",
              "id": 1028,
              "type": "Object",
              "required": false,
              "desc": "user information"
            },
            {
              "treeId": 4051144,
              "data": [],
              "children": [],
              "name": "client",
              "id": 1028,
              "type": "String",
              "required": true,
              "desc": "ISV Name, ISV: ISV English or Pinyin Name, Merchant ERP: Seller - Merchant English or Pinyin Name"
            },
            {
              "treeId": 4051145,
              "data": [],
              "children": [],
              "name": "locale",
              "id": 1028,
              "type": "String",
              "required": false,
              "desc": "muti language"
            }
          ],
          "id": 1028
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 3702,
        "desc": "Obtain logistics sheet cloud printing data",
        "outputParameters": {
          "data": [
            {
              "treeId": 4051146,
              "data": [],
              "children": [
                {
                  "treeId": 4051147,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1030,
                  "type": "Boolean",
                  "required": false,
                  "desc": "whether it is success or not"
                },
                {
                  "treeId": 4051148,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1030,
                  "type": "String",
                  "required": false,
                  "desc": "error code"
                },
                {
                  "treeId": 4051149,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 1030,
                  "type": "String",
                  "required": false,
                  "desc": "error message"
                },
                {
                  "treeId": 4051150,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4051151,
                      "data": [],
                      "children": [],
                      "name": "print_data",
                      "id": 1030,
                      "type": "String",
                      "required": false,
                      "desc": "logistics sheet cloud printing data"
                    },
                    {
                      "treeId": 4051152,
                      "data": [],
                      "children": [],
                      "name": "print_data_md5",
                      "id": 1030,
                      "type": "String",
                      "required": false,
                      "desc": "MD5 encrypted string for logistics sheet cloud printing data"
                    }
                  ],
                  "name": "data",
                  "id": 1030,
                  "type": "Object",
                  "required": false,
                  "desc": "data"
                }
              ],
              "name": "result",
              "id": 1030,
              "type": "Object",
              "required": false,
              "desc": "result"
            }
          ],
          "id": 1030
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

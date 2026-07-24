# Inquire Business License

- Category: AE-Affiliate (21407)
- Path: `/aliexpress/xinghe/merchant/license/get`
- Method: `GET/POST`
- Doc ID: `1468`
- Latest update: 2023-12-12 16:51:44
- View count at download: 11310
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21407&path=%2Faliexpress%2Fxinghe%2Fmerchant%2Flicense%2Fget&methodType=GET%2FPOST

## Description

Inquire Business License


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
| param0 | Object | Yes | 请求参数 |
| &nbsp;&nbsp;&nbsp;sellerAdminSeq | String | Yes | 商家id |
| &nbsp;&nbsp;&nbsp;channel | String | No | 渠道 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 返回值 |
| &nbsp;&nbsp;&nbsp;retry_able | Boolean | Yes | 是否可重试 |
| &nbsp;&nbsp;&nbsp;data | Object | Yes | dto |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;file_name | String | Yes | 文件名 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;content | String | Yes | base64 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 是否成功 |
| &nbsp;&nbsp;&nbsp;result_code | String | Yes | 异常码 |
| &nbsp;&nbsp;&nbsp;result_message | String | Yes | 异常信息 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "/aliexpress/xinghe/merchant/license/get_response": {
 "result": {
 "retry_able": "false",
 "data": {
 "file_name": "S4e1b63446f26432a82b2bfe30e61197cC.jpg",
 "content": "xxxxxxx"
 },
 "result_message": "查询营业执照失败",
 "success": "true",
 "result_code": "GET_LICENSE_FAILED"
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "retry_able": "false",
 "data": {
 "file_name": "S4e1b63446f26432a82b2bfe30e61197cC.jpg",
 "content": "xxxxxxx"
 },
 "result_message": "查询营业执照失败",
 "success": "true",
 "result_code": "GET_LICENSE_FAILED"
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
      "demo": "{   \"retryAble\": false,   \"data\": {     \"fileName\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",     \"class\": \"com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.SellerLicenseFileDTO\",     \"content\": \"xxxxxxx\"   },   \"success\": true,\"resultCode\": \"GET_LICENSE_FAILED\",   \"resultMessage\": \"查询营业执照失败\",   \"class\": \"com.alibaba.global.ad.bp.external.common.service.facade.base.Response\" }",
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
          "paramName": "retry_able",
          "demo": "false",
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4071705,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "retryAble",
          "parentId": 4071704,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否可重试\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "{     \"fileName\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",     \"class\": \"com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.SellerLicenseFileDTO\",     \"content\": \"xxxxxxx\"   }",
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
              "paramName": "file_name",
              "demo": "S4e1b63446f26432a82b2bfe30e61197cC.jpg",
              "required": true,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4071707,
              "apiId": "301561",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "fileName",
              "parentId": 4071706,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"文件名\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "content",
              "demo": "xxxxxxx",
              "required": true,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4071708,
              "apiId": "301561",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "content",
              "parentId": 4071706,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"base64\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4071706,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4071704,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.SellerLicenseFileDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"dto\"}]"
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
          "id": 4071709,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4071704,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否成功\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "result_code",
          "demo": "GET_LICENSE_FAILED",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4071710,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "resultCode",
          "parentId": 4071704,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"异常码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "result_message",
          "demo": "查询营业执照失败",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4071711,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "resultMessage",
          "parentId": 4071704,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"异常信息\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4071704,
      "apiId": "301561",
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
      "serviceParamPath": "com.alibaba.global.ad.bp.external.common.service.facade.base.Response",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回值\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "param0",
      "demo": "{ \"sellerAdminSeq\":\"200689478\",\"channel\":\"FACEBOOK\" }",
      "required": true,
      "paramType": "Object",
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
          "paramName": "sellerAdminSeq",
          "demo": "\"200689478\"",
          "required": true,
          "paramType": "String",
          "mappingValue": "seller_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4071702,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "sellerAdminSeq",
          "parentId": 4071701,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"商家id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel",
          "demo": "\"FACEBOOK\"",
          "required": false,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4071703,
          "apiId": "301561",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channel",
          "parentId": 4071701,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4071701,
      "apiId": "301561",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.QueryBizLicenseRequest",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"请求参数\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/xinghe/merchant/license/get\");\nrequest.addApiParameter(\"param0\", \"{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/xinghe/merchant/license/get');\n$request->addApiParam('param0','{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/xinghe/merchant/license/get\");\nrequest.AddApiParameter(\"param0\", \"{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/xinghe/merchant/license/get')\nrequest.add_api_parameter(\"param0\", \"{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/xinghe/merchant/license/get')\nrequest.add_api_param('param0', '{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/aliexpress/xinghe/merchant/license/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814062098' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22sellerAdminSeq%22%3A%22%5C%22200689478%5C%22%22%2C%22channel%22%3A%22%5C%22FACEBOOK%5C%22%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2090,
  "complexResponseCode": "{\n  \"/aliexpress/xinghe/merchant/license/get_response\": {\n    \"result\": {\n      \"retry_able\": \"false\",\n      \"data\": {\n        \"file_name\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",\n        \"content\": \"xxxxxxx\"\n      },\n      \"result_message\": \"查询营业执照失败\",\n      \"success\": \"true\",\n      \"result_code\": \"GET_LICENSE_FAILED\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"retry_able\": \"false\",\n    \"data\": {\n      \"file_name\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",\n      \"content\": \"xxxxxxx\"\n    },\n    \"result_message\": \"查询营业执照失败\",\n    \"success\": \"true\",\n    \"result_code\": \"GET_LICENSE_FAILED\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1468,
    "lastModified": "2023-12-12 16:51:44",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 11310,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1468,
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
          "id": 2091
        },
        "title": "Inquire Business License",
        "path": "/aliexpress/xinghe/merchant/license/get",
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
                  "demo": "{   \"retryAble\": false,   \"data\": {     \"fileName\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",     \"class\": \"com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.SellerLicenseFileDTO\",     \"content\": \"xxxxxxx\"   },   \"success\": true,\"resultCode\": \"GET_LICENSE_FAILED\",   \"resultMessage\": \"查询营业执照失败\",   \"class\": \"com.alibaba.global.ad.bp.external.common.service.facade.base.Response\" }",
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
                      "paramName": "retry_able",
                      "demo": "false",
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4071705,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "retryAble",
                      "parentId": 4071704,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否可重试\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "{     \"fileName\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",     \"class\": \"com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.SellerLicenseFileDTO\",     \"content\": \"xxxxxxx\"   }",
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
                          "paramName": "file_name",
                          "demo": "S4e1b63446f26432a82b2bfe30e61197cC.jpg",
                          "required": true,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4071707,
                          "apiId": "301561",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "fileName",
                          "parentId": 4071706,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"文件名\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "content",
                          "demo": "xxxxxxx",
                          "required": true,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4071708,
                          "apiId": "301561",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "content",
                          "parentId": 4071706,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"base64\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4071706,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4071704,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.SellerLicenseFileDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"dto\"}]"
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
                      "id": 4071709,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4071704,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否成功\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "result_code",
                      "demo": "GET_LICENSE_FAILED",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4071710,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "resultCode",
                      "parentId": 4071704,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"异常码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "result_message",
                      "demo": "查询营业执照失败",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4071711,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "resultMessage",
                      "parentId": 4071704,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"异常信息\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4071704,
                  "apiId": "301561",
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
                  "serviceParamPath": "com.alibaba.global.ad.bp.external.common.service.facade.base.Response",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回值\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "param0",
                  "demo": "{ \"sellerAdminSeq\":\"200689478\",\"channel\":\"FACEBOOK\" }",
                  "required": true,
                  "paramType": "Object",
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
                      "paramName": "sellerAdminSeq",
                      "demo": "\"200689478\"",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "seller_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4071702,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "sellerAdminSeq",
                      "parentId": 4071701,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"商家id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel",
                      "demo": "\"FACEBOOK\"",
                      "required": false,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4071703,
                      "apiId": "301561",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channel",
                      "parentId": 4071701,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4071701,
                  "apiId": "301561",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.alibaba.global.ad.bp.external.common.service.facade.request.agent.third.QueryBizLicenseRequest",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"请求参数\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/aliexpress/xinghe/merchant/license/get\");\nrequest.addApiParameter(\"param0\", \"{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/aliexpress/xinghe/merchant/license/get');\n$request->addApiParam('param0','{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/aliexpress/xinghe/merchant/license/get\");\nrequest.AddApiParameter(\"param0\", \"{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/aliexpress/xinghe/merchant/license/get')\nrequest.add_api_parameter(\"param0\", \"{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/aliexpress/xinghe/merchant/license/get')\nrequest.add_api_param('param0', '{\\\"sellerAdminSeq\\\":\\\"\\\\\\\"200689478\\\\\\\"\\\",\\\"channel\\\":\\\"\\\\\\\"FACEBOOK\\\\\\\"\\\"}')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/aliexpress/xinghe/merchant/license/get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814062098' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22sellerAdminSeq%22%3A%22%5C%22200689478%5C%22%22%2C%22channel%22%3A%22%5C%22FACEBOOK%5C%22%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2090,
              "complexResponseCode": "{\n  \"/aliexpress/xinghe/merchant/license/get_response\": {\n    \"result\": {\n      \"retry_able\": \"false\",\n      \"data\": {\n        \"file_name\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",\n        \"content\": \"xxxxxxx\"\n      },\n      \"result_message\": \"查询营业执照失败\",\n      \"success\": \"true\",\n      \"result_code\": \"GET_LICENSE_FAILED\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"retry_able\": \"false\",\n    \"data\": {\n      \"file_name\": \"S4e1b63446f26432a82b2bfe30e61197cC.jpg\",\n      \"content\": \"xxxxxxx\"\n    },\n    \"result_message\": \"查询营业执照失败\",\n    \"success\": \"true\",\n    \"result_code\": \"GET_LICENSE_FAILED\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2090
        },
        "endpointParams": {
          "data": [],
          "id": 2091
        },
        "lastModified": "2023-12-12 16:51:44",
        "parameters": {
          "data": [
            {
              "treeId": 4071701,
              "data": [],
              "children": [
                {
                  "treeId": 4071702,
                  "data": [],
                  "children": [],
                  "name": "sellerAdminSeq",
                  "id": 2091,
                  "type": "String",
                  "required": true,
                  "desc": "商家id"
                },
                {
                  "treeId": 4071703,
                  "data": [],
                  "children": [],
                  "name": "channel",
                  "id": 2091,
                  "type": "String",
                  "required": false,
                  "desc": "渠道"
                }
              ],
              "name": "param0",
              "id": 2091,
              "type": "Object",
              "required": true,
              "desc": "请求参数"
            }
          ],
          "id": 2091
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 11310,
        "desc": "Inquire Business License",
        "outputParameters": {
          "data": [
            {
              "treeId": 4071704,
              "data": [],
              "children": [
                {
                  "treeId": 4071705,
                  "data": [],
                  "children": [],
                  "name": "retry_able",
                  "id": 2093,
                  "type": "Boolean",
                  "required": true,
                  "desc": "是否可重试"
                },
                {
                  "treeId": 4071706,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4071707,
                      "data": [],
                      "children": [],
                      "name": "file_name",
                      "id": 2093,
                      "type": "String",
                      "required": true,
                      "desc": "文件名"
                    },
                    {
                      "treeId": 4071708,
                      "data": [],
                      "children": [],
                      "name": "content",
                      "id": 2093,
                      "type": "String",
                      "required": true,
                      "desc": "base64"
                    }
                  ],
                  "name": "data",
                  "id": 2093,
                  "type": "Object",
                  "required": true,
                  "desc": "dto"
                },
                {
                  "treeId": 4071709,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2093,
                  "type": "Boolean",
                  "required": true,
                  "desc": "是否成功"
                },
                {
                  "treeId": 4071710,
                  "data": [],
                  "children": [],
                  "name": "result_code",
                  "id": 2093,
                  "type": "String",
                  "required": true,
                  "desc": "异常码"
                },
                {
                  "treeId": 4071711,
                  "data": [],
                  "children": [],
                  "name": "result_message",
                  "id": 2093,
                  "type": "String",
                  "required": true,
                  "desc": "异常信息"
                }
              ],
              "name": "result",
              "id": 2093,
              "type": "Object",
              "required": true,
              "desc": "返回值"
            }
          ],
          "id": 2093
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

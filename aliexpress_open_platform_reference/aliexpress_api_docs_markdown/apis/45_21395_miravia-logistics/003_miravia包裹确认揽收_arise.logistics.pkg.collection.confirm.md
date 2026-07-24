# Miravia包裹确认揽收

- Category: MIRAVIA-Logistics (21395)
- Path: `arise.logistics.pkg.collection.confirm`
- Method: `post`
- Doc ID: `1626`
- Latest update: 2024-05-31 09:22:03
- View count at download: 829
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21395&path=arise.logistics.pkg.collection.confirm&methodType=post

## Description

Seller 确认包裹揽收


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
| package_confirm_request | Object | Yes | 确认揽收的包裹信息 |
| &nbsp;&nbsp;&nbsp;package_id_list | String[] | Yes | 包裹id列表 |
| &nbsp;&nbsp;&nbsp;seller_id | String | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query） |
| &nbsp;&nbsp;&nbsp;channel_type | String | Yes | 渠道（可以在这个API中查询：global.seller.relation.query） |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 确认揽收操作结果 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 请求成功与否 |
| &nbsp;&nbsp;&nbsp;operation_result | Object | Yes | 操作结果 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;operate_msg | String | Yes | 操作消息 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;packages | Object[] | Yes | 成功操作的包裹 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;package_id | String | Yes | 包裹ID |
| &nbsp;&nbsp;&nbsp;error_message | String | Yes | 错误信息 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误码 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "arise_logistics_pkg_collection_confirm_response": {
 "result": {
 "error_message": "xxxxx",
 "success": "true",
 "operation_result": {
 "packages": [
 {
 "package_id": "FP048612563019"
 }
 ],
 "operate_msg": "xxxx"
 },
 "error_code": "SYSTEM_ERROR"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_message": "xxxxx",
 "success": "true",
 "operation_result": {
 "packages": [
 {
 "package_id": "FP048612563019"
 }
 ],
 "operate_msg": "xxxx"
 },
 "error_code": "SYSTEM_ERROR"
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
      "demo": "{}",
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
          "id": 4091020,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4091019,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"请求成功与否\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "operation_result",
          "demo": "{}",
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
              "paramName": "operate_msg",
              "demo": "xxxx",
              "required": true,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4091022,
              "apiId": "301929",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "operateResult",
              "parentId": 4091021,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"操作消息\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "3",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "packages",
              "demo": "[{}]",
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
                  "paramName": "package_id",
                  "demo": "FP048612563019",
                  "required": true,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4091024,
                  "apiId": "301929",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "packageId",
                  "parentId": 4091023,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"包裹ID\"}]"
                }
              ],
              "maxListSize": "",
              "id": 4091023,
              "apiId": "301929",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "sellerOperationPackageResList",
              "parentId": 4091021,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.util.List<com.arise.seller.fulfill.api.model.SellerOperationPackageResDTO>",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"成功操作的包裹\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4091021,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "sellerOperationResultDTO",
          "parentId": 4091019,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "com.arise.seller.fulfill.api.model.SellerOperationResultDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"操作结果\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_message",
          "demo": "xxxxx",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4091025,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4091019,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "SYSTEM_ERROR",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4091026,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4091019,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4091019,
      "apiId": "301929",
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
      "serviceParamPath": "com.alibaba.csp.fulfillment.dto.api.PackageOperationApiResponseDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"确认揽收操作结果\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "2",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "package_confirm_request",
      "demo": "{}",
      "required": true,
      "paramType": "Object",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "package_id_list",
          "demo": "FP000411546124",
          "required": true,
          "paramType": "String[]",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4088938,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "packageIdList",
          "parentId": 4088937,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.util.List<java.lang.String>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"包裹id列表\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "seller_id",
          "demo": "4000112032005",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4088939,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "sellerId",
          "parentId": 4088937,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel_type",
          "demo": "ARISE_ES",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4088940,
          "apiId": "301929",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelType",
          "parentId": 4088937,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4088937,
      "apiId": "301929",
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
      "serviceParamPath": "com.alibaba.csp.fulfillment.dto.api.PackageConfirmCollectionApiRequestDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"确认揽收的包裹信息\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"arise.logistics.pkg.collection.confirm\");\nrequest.addApiParameter(\"package_confirm_request\", \"{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('arise.logistics.pkg.collection.confirm');\n$request->addApiParam('package_confirm_request','{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"arise.logistics.pkg.collection.confirm\");\nrequest.AddApiParameter(\"package_confirm_request\", \"{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('arise.logistics.pkg.collection.confirm')\nrequest.add_api_parameter(\"package_confirm_request\", \"{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('arise.logistics.pkg.collection.confirm')\nrequest.add_api_param('package_confirm_request', '{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'arise.logistics.pkg.collection.confirm' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814772229' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'package_confirm_request=%7B%22channel_type%22%3A%22ARISE_ES%22%2C%22package_id_list%22%3A%5B%22FP000411546124%22%2C%22FP000411546124%22%5D%2C%22seller_id%22%3A%224000112032005%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2254,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"arise_logistics_pkg_collection_confirm_response\": {\n    \"result\": {\n      \"error_message\": \"xxxxx\",\n      \"success\": \"true\",\n      \"operation_result\": {\n        \"packages\": [\n          {\n            \"package_id\": \"FP048612563019\"\n          }\n        ],\n        \"operate_msg\": \"xxxx\"\n      },\n      \"error_code\": \"SYSTEM_ERROR\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_message\": \"xxxxx\",\n    \"success\": \"true\",\n    \"operation_result\": {\n      \"packages\": [\n        {\n          \"package_id\": \"FP048612563019\"\n        }\n      ],\n      \"operate_msg\": \"xxxx\"\n    },\n    \"error_code\": \"SYSTEM_ERROR\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1626,
    "lastModified": "2024-05-31 09:22:03",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 829,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "post",
        "docId": 1626,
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
          "id": 2255
        },
        "title": "Miravia包裹确认揽收",
        "path": "arise.logistics.pkg.collection.confirm",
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
                  "demo": "{}",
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
                      "id": 4091020,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4091019,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"请求成功与否\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "operation_result",
                      "demo": "{}",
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
                          "paramName": "operate_msg",
                          "demo": "xxxx",
                          "required": true,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4091022,
                          "apiId": "301929",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "operateResult",
                          "parentId": 4091021,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"操作消息\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "3",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "packages",
                          "demo": "[{}]",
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
                              "paramName": "package_id",
                              "demo": "FP048612563019",
                              "required": true,
                              "paramType": "1",
                              "mappingValue": "",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4091024,
                              "apiId": "301929",
                              "docVisible": true,
                              "paramOrder": "",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "packageId",
                              "parentId": 4091023,
                              "dataSecurityLevel": "C2",
                              "serviceParamPath": "java.lang.String",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"包裹ID\"}]"
                            }
                          ],
                          "maxListSize": "",
                          "id": 4091023,
                          "apiId": "301929",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "sellerOperationPackageResList",
                          "parentId": 4091021,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.util.List<com.arise.seller.fulfill.api.model.SellerOperationPackageResDTO>",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"成功操作的包裹\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4091021,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "sellerOperationResultDTO",
                      "parentId": 4091019,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "com.arise.seller.fulfill.api.model.SellerOperationResultDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"操作结果\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_message",
                      "demo": "xxxxx",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4091025,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4091019,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "SYSTEM_ERROR",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4091026,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4091019,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4091019,
                  "apiId": "301929",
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
                  "serviceParamPath": "com.alibaba.csp.fulfillment.dto.api.PackageOperationApiResponseDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"确认揽收操作结果\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "package_confirm_request",
                  "demo": "{}",
                  "required": true,
                  "paramType": "Object",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "package_id_list",
                      "demo": "FP000411546124",
                      "required": true,
                      "paramType": "String[]",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4088938,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "packageIdList",
                      "parentId": 4088937,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.util.List<java.lang.String>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"包裹id列表\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "seller_id",
                      "demo": "4000112032005",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4088939,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "sellerId",
                      "parentId": 4088937,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel_type",
                      "demo": "ARISE_ES",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4088940,
                      "apiId": "301929",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelType",
                      "parentId": 4088937,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道（可以在这个API中查询：global.seller.relation.query）\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4088937,
                  "apiId": "301929",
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
                  "serviceParamPath": "com.alibaba.csp.fulfillment.dto.api.PackageConfirmCollectionApiRequestDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"确认揽收的包裹信息\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"arise.logistics.pkg.collection.confirm\");\nrequest.addApiParameter(\"package_confirm_request\", \"{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('arise.logistics.pkg.collection.confirm');\n$request->addApiParam('package_confirm_request','{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"arise.logistics.pkg.collection.confirm\");\nrequest.AddApiParameter(\"package_confirm_request\", \"{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('arise.logistics.pkg.collection.confirm')\nrequest.add_api_parameter(\"package_confirm_request\", \"{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('arise.logistics.pkg.collection.confirm')\nrequest.add_api_param('package_confirm_request', '{\\\"channel_type\\\":\\\"ARISE_ES\\\",\\\"package_id_list\\\":[\\\"FP000411546124\\\",\\\"FP000411546124\\\"],\\\"seller_id\\\":\\\"4000112032005\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'arise.logistics.pkg.collection.confirm' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814772229' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'package_confirm_request=%7B%22channel_type%22%3A%22ARISE_ES%22%2C%22package_id_list%22%3A%5B%22FP000411546124%22%2C%22FP000411546124%22%5D%2C%22seller_id%22%3A%224000112032005%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2254,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"arise_logistics_pkg_collection_confirm_response\": {\n    \"result\": {\n      \"error_message\": \"xxxxx\",\n      \"success\": \"true\",\n      \"operation_result\": {\n        \"packages\": [\n          {\n            \"package_id\": \"FP048612563019\"\n          }\n        ],\n        \"operate_msg\": \"xxxx\"\n      },\n      \"error_code\": \"SYSTEM_ERROR\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_message\": \"xxxxx\",\n    \"success\": \"true\",\n    \"operation_result\": {\n      \"packages\": [\n        {\n          \"package_id\": \"FP048612563019\"\n        }\n      ],\n      \"operate_msg\": \"xxxx\"\n    },\n    \"error_code\": \"SYSTEM_ERROR\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2254
        },
        "endpointParams": {
          "data": [],
          "id": 2255
        },
        "lastModified": "2024-05-31 09:22:03",
        "parameters": {
          "data": [
            {
              "treeId": 4088937,
              "data": [],
              "children": [
                {
                  "treeId": 4088938,
                  "data": [],
                  "children": [],
                  "name": "package_id_list",
                  "id": 2255,
                  "type": "String[]",
                  "required": true,
                  "desc": "包裹id列表"
                },
                {
                  "treeId": 4088939,
                  "data": [],
                  "children": [],
                  "name": "seller_id",
                  "id": 2255,
                  "type": "String",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）"
                },
                {
                  "treeId": 4088940,
                  "data": [],
                  "children": [],
                  "name": "channel_type",
                  "id": 2255,
                  "type": "String",
                  "required": true,
                  "desc": "渠道（可以在这个API中查询：global.seller.relation.query）"
                }
              ],
              "name": "package_confirm_request",
              "id": 2255,
              "type": "Object",
              "required": true,
              "desc": "确认揽收的包裹信息"
            }
          ],
          "id": 2255
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 829,
        "desc": "Seller 确认包裹揽收",
        "outputParameters": {
          "data": [
            {
              "treeId": 4091019,
              "data": [],
              "children": [
                {
                  "treeId": 4091020,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2257,
                  "type": "Boolean",
                  "required": true,
                  "desc": "请求成功与否"
                },
                {
                  "treeId": 4091021,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4091022,
                      "data": [],
                      "children": [],
                      "name": "operate_msg",
                      "id": 2257,
                      "type": "String",
                      "required": true,
                      "desc": "操作消息"
                    },
                    {
                      "treeId": 4091023,
                      "data": [],
                      "children": [
                        {
                          "treeId": 4091024,
                          "data": [],
                          "children": [],
                          "name": "package_id",
                          "id": 2257,
                          "type": "String",
                          "required": true,
                          "desc": "包裹ID"
                        }
                      ],
                      "name": "packages",
                      "id": 2257,
                      "type": "Object[]",
                      "required": true,
                      "desc": "成功操作的包裹"
                    }
                  ],
                  "name": "operation_result",
                  "id": 2257,
                  "type": "Object",
                  "required": true,
                  "desc": "操作结果"
                },
                {
                  "treeId": 4091025,
                  "data": [],
                  "children": [],
                  "name": "error_message",
                  "id": 2257,
                  "type": "String",
                  "required": true,
                  "desc": "错误信息"
                },
                {
                  "treeId": 4091026,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 2257,
                  "type": "String",
                  "required": true,
                  "desc": "错误码"
                }
              ],
              "name": "result",
              "id": 2257,
              "type": "Object",
              "required": true,
              "desc": "确认揽收操作结果"
            }
          ],
          "id": 2257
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

# AE仓发发货单-取消发货单

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.co.erp.cancel`
- Method: `post`
- Doc ID: `1670`
- Latest update: 2024-08-12 09:49:24
- View count at download: 1254
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.co.erp.cancel&methodType=post

## Description

AE仓发发货单-取消发货单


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
| channel_user_id | Number | No | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id，全托管必填，半托管非必填 |
| merchant_code | String | Yes | 经营组织 {全托管:AECHOICE；半托管：AEFF} |
| consign_order_no | String | Yes | 发货单号 |
| cancel_reason | String | No | 备注取消原因 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | demo |
| &nbsp;&nbsp;&nbsp;data | Object | No | demo |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;status | String | No | demo |
| &nbsp;&nbsp;&nbsp;success | Boolean | No | 是否成功 |
| &nbsp;&nbsp;&nbsp;error_code | String | No | 错误码 |
| &nbsp;&nbsp;&nbsp;error_msg | String | No | 描述 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| LC_FAIL_WHC_ORDER_CANCEL_FORBIDDEN | The logistics system does not allow for cancellation | The logistics system does not allow for cancellation |
| LC_FAIL_WHC_ORDER_CANCEL_WMS_FAILED | Fail to cancel the logistics order | Please try again later. |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_ascp_co_erp_cancel_response": {
 "result": {
 "error_msg": "OK",
 "data": {
 "status": "demo"
 },
 "success": "true",
 "error_code": "empty"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "OK",
 "data": {
 "status": "demo"
 },
 "success": "true",
 "error_code": "empty"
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
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result",
      "demo": "demo",
      "required": false,
      "paramType": "4",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "demo",
          "required": false,
          "paramType": "4",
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
              "paramName": "status",
              "demo": "demo",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4121919,
              "apiId": "302790",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "status",
              "parentId": 4121918,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"demo\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4121918,
          "apiId": "302790",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4121917,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "com.aidc.inbound.erp.openapi.dto.SimpleResult",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"demo\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "success",
          "demo": "true",
          "required": false,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4121920,
          "apiId": "302790",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4121917,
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
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "empty",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4121921,
          "apiId": "302790",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4121917,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "OK",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4121922,
          "apiId": "302790",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "message",
          "parentId": 4121917,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"描述\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4121917,
      "apiId": "302790",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "com.wdk.infrastructure.foundation.client.result.DataResult<com.aidc.inbound.erp.openapi.dto.SimpleResult>",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"demo\"}]"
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
      "paramName": "channel_user_id",
      "demo": "1234",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4121912,
      "apiId": "302790",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "channelUserId",
      "parentId": 4121909,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id，全托管必填，半托管非必填\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "merchant_code",
      "demo": "AECHOICE",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4121913,
      "apiId": "302790",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "merchantCode",
      "parentId": 4121909,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"经营组织 {全托管:AECHOICE；半托管：AEFF}\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "consign_order_no",
      "demo": "IOCN1001",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4121914,
      "apiId": "302790",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "consignOrderNo",
      "parentId": 4121909,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"发货单号\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "cancel_reason",
      "demo": "备货量偏高",
      "required": false,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4121915,
      "apiId": "302790",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "cancelReason",
      "parentId": 4121909,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"备注取消原因\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.co.erp.cancel\");\nrequest.addApiParameter(\"channel_user_id\", \"1234\");\nrequest.addApiParameter(\"merchant_code\", \"AECHOICE\");\nrequest.addApiParameter(\"consign_order_no\", \"IOCN1001\");\nrequest.addApiParameter(\"cancel_reason\", \"\\u5907\\u8D27\\u91CF\\u504F\\u9AD8\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.co.erp.cancel');\n$request->addApiParam('channel_user_id','1234');\n$request->addApiParam('merchant_code','AECHOICE');\n$request->addApiParam('consign_order_no','IOCN1001');\n$request->addApiParam('cancel_reason','\\u5907\\u8D27\\u91CF\\u504F\\u9AD8');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.co.erp.cancel\");\nrequest.AddApiParameter(\"channel_user_id\", \"1234\");\nrequest.AddApiParameter(\"merchant_code\", \"AECHOICE\");\nrequest.AddApiParameter(\"consign_order_no\", \"IOCN1001\");\nrequest.AddApiParameter(\"cancel_reason\", \"\\u5907\\u8D27\\u91CF\\u504F\\u9AD8\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.co.erp.cancel')\nrequest.add_api_parameter(\"channel_user_id\", \"1234\")\nrequest.add_api_parameter(\"merchant_code\", \"AECHOICE\")\nrequest.add_api_parameter(\"consign_order_no\", \"IOCN1001\")\nrequest.add_api_parameter(\"cancel_reason\", \"\\u5907\\u8D27\\u91CF\\u504F\\u9AD8\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.co.erp.cancel')\nrequest.add_api_param('channel_user_id', '1234')\nrequest.add_api_param('merchant_code', 'AECHOICE')\nrequest.add_api_param('consign_order_no', 'IOCN1001')\nrequest.add_api_param('cancel_reason', '\\u5907\\u8D27\\u91CF\\u504F\\u9AD8')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.co.erp.cancel' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814282720' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_user_id=1234' \\\n-d 'merchant_code=AECHOICE' \\\n-d 'consign_order_no=IOCN1001' \\\n-d 'cancel_reason=%E5%A4%87%E8%B4%A7%E9%87%8F%E5%81%8F%E9%AB%98' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2378,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_co_erp_cancel_response\": {\n    \"result\": {\n      \"error_msg\": \"OK\",\n      \"data\": {\n        \"status\": \"demo\"\n      },\n      \"success\": \"true\",\n      \"error_code\": \"empty\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"OK\",\n    \"data\": {\n      \"status\": \"demo\"\n    },\n    \"success\": \"true\",\n    \"error_code\": \"empty\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1670,
    "lastModified": "2024-08-12 09:49:24",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1254,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "post",
        "docId": 1670,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "The logistics system does not allow for cancellation",
              "code": "LC_FAIL_WHC_ORDER_CANCEL_FORBIDDEN",
              "data": [],
              "solution": "The logistics system does not allow for cancellation",
              "id": 2380
            },
            {
              "codeDesc": "Fail to cancel the logistics order",
              "code": "LC_FAIL_WHC_ORDER_CANCEL_WMS_FAILED",
              "data": [],
              "solution": "Please try again later.",
              "id": 2380
            }
          ],
          "id": 2380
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
          "id": 2379
        },
        "title": "AE仓发发货单-取消发货单",
        "path": "aliexpress.ascp.co.erp.cancel",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "2",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result",
                  "demo": "demo",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "demo",
                      "required": false,
                      "paramType": "4",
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
                          "paramName": "status",
                          "demo": "demo",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4121919,
                          "apiId": "302790",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "status",
                          "parentId": 4121918,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"demo\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4121918,
                      "apiId": "302790",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4121917,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "com.aidc.inbound.erp.openapi.dto.SimpleResult",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"demo\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "success",
                      "demo": "true",
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4121920,
                      "apiId": "302790",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4121917,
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
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "empty",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4121921,
                      "apiId": "302790",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4121917,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "OK",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4121922,
                      "apiId": "302790",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "message",
                      "parentId": 4121917,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"描述\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4121917,
                  "apiId": "302790",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "com.wdk.infrastructure.foundation.client.result.DataResult<com.aidc.inbound.erp.openapi.dto.SimpleResult>",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"demo\"}]"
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
                  "paramName": "channel_user_id",
                  "demo": "1234",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4121912,
                  "apiId": "302790",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "channelUserId",
                  "parentId": 4121909,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id，全托管必填，半托管非必填\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "merchant_code",
                  "demo": "AECHOICE",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4121913,
                  "apiId": "302790",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "merchantCode",
                  "parentId": 4121909,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"经营组织 {全托管:AECHOICE；半托管：AEFF}\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "consign_order_no",
                  "demo": "IOCN1001",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4121914,
                  "apiId": "302790",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "consignOrderNo",
                  "parentId": 4121909,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"发货单号\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "cancel_reason",
                  "demo": "备货量偏高",
                  "required": false,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4121915,
                  "apiId": "302790",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "cancelReason",
                  "parentId": 4121909,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"备注取消原因\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.co.erp.cancel\");\nrequest.addApiParameter(\"channel_user_id\", \"1234\");\nrequest.addApiParameter(\"merchant_code\", \"AECHOICE\");\nrequest.addApiParameter(\"consign_order_no\", \"IOCN1001\");\nrequest.addApiParameter(\"cancel_reason\", \"\\u5907\\u8D27\\u91CF\\u504F\\u9AD8\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.co.erp.cancel');\n$request->addApiParam('channel_user_id','1234');\n$request->addApiParam('merchant_code','AECHOICE');\n$request->addApiParam('consign_order_no','IOCN1001');\n$request->addApiParam('cancel_reason','\\u5907\\u8D27\\u91CF\\u504F\\u9AD8');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.co.erp.cancel\");\nrequest.AddApiParameter(\"channel_user_id\", \"1234\");\nrequest.AddApiParameter(\"merchant_code\", \"AECHOICE\");\nrequest.AddApiParameter(\"consign_order_no\", \"IOCN1001\");\nrequest.AddApiParameter(\"cancel_reason\", \"\\u5907\\u8D27\\u91CF\\u504F\\u9AD8\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.co.erp.cancel')\nrequest.add_api_parameter(\"channel_user_id\", \"1234\")\nrequest.add_api_parameter(\"merchant_code\", \"AECHOICE\")\nrequest.add_api_parameter(\"consign_order_no\", \"IOCN1001\")\nrequest.add_api_parameter(\"cancel_reason\", \"\\u5907\\u8D27\\u91CF\\u504F\\u9AD8\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.co.erp.cancel')\nrequest.add_api_param('channel_user_id', '1234')\nrequest.add_api_param('merchant_code', 'AECHOICE')\nrequest.add_api_param('consign_order_no', 'IOCN1001')\nrequest.add_api_param('cancel_reason', '\\u5907\\u8D27\\u91CF\\u504F\\u9AD8')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.co.erp.cancel' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814282720' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'channel_user_id=1234' \\\n-d 'merchant_code=AECHOICE' \\\n-d 'consign_order_no=IOCN1001' \\\n-d 'cancel_reason=%E5%A4%87%E8%B4%A7%E9%87%8F%E5%81%8F%E9%AB%98' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2378,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_co_erp_cancel_response\": {\n    \"result\": {\n      \"error_msg\": \"OK\",\n      \"data\": {\n        \"status\": \"demo\"\n      },\n      \"success\": \"true\",\n      \"error_code\": \"empty\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"OK\",\n    \"data\": {\n      \"status\": \"demo\"\n    },\n    \"success\": \"true\",\n    \"error_code\": \"empty\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2378
        },
        "endpointParams": {
          "data": [],
          "id": 2379
        },
        "lastModified": "2024-08-12 09:49:24",
        "parameters": {
          "data": [
            {
              "treeId": 4121912,
              "data": [],
              "children": [],
              "name": "channel_user_id",
              "id": 2379,
              "type": "Number",
              "required": false,
              "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id，全托管必填，半托管非必填"
            },
            {
              "treeId": 4121913,
              "data": [],
              "children": [],
              "name": "merchant_code",
              "id": 2379,
              "type": "String",
              "required": true,
              "desc": "经营组织 {全托管:AECHOICE；半托管：AEFF}"
            },
            {
              "treeId": 4121914,
              "data": [],
              "children": [],
              "name": "consign_order_no",
              "id": 2379,
              "type": "String",
              "required": true,
              "desc": "发货单号"
            },
            {
              "treeId": 4121915,
              "data": [],
              "children": [],
              "name": "cancel_reason",
              "id": 2379,
              "type": "String",
              "required": false,
              "desc": "备注取消原因"
            }
          ],
          "id": 2379
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1254,
        "desc": "AE仓发发货单-取消发货单",
        "outputParameters": {
          "data": [
            {
              "treeId": 4121917,
              "data": [],
              "children": [
                {
                  "treeId": 4121918,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4121919,
                      "data": [],
                      "children": [],
                      "name": "status",
                      "id": 2381,
                      "type": "String",
                      "required": false,
                      "desc": "demo"
                    }
                  ],
                  "name": "data",
                  "id": 2381,
                  "type": "Object",
                  "required": false,
                  "desc": "demo"
                },
                {
                  "treeId": 4121920,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2381,
                  "type": "Boolean",
                  "required": false,
                  "desc": "是否成功"
                },
                {
                  "treeId": 4121921,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 2381,
                  "type": "String",
                  "required": false,
                  "desc": "错误码"
                },
                {
                  "treeId": 4121922,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 2381,
                  "type": "String",
                  "required": false,
                  "desc": "描述"
                }
              ],
              "name": "result",
              "id": 2381,
              "type": "Object",
              "required": false,
              "desc": "demo"
            }
          ],
          "id": 2381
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

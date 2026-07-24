# AE-JIT单-采购单确认

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.po.confirmPurchaseOrder`
- Method: `GET/POST`
- Doc ID: `1219`
- Latest update: 2023-02-17 11:44:01
- View count at download: 6127
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.po.confirmPurchaseOrder&methodType=GET%2FPOST

## Description

非JIT不可使用。仅支持AE-JIT单-采购单确认。(比如: AE仓发备货单使用其他接口确认)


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
| param0 | Object | No | 非JIT不可使用。仅支持AE-JIT单-采购单确认。(比如: AE仓发备货单使用其他接口确认) |
| &nbsp;&nbsp;&nbsp;purchase_order_no | String | Yes | 采购单号 |
| &nbsp;&nbsp;&nbsp;biz_type | Number | Yes | 行业账套编码 |
| &nbsp;&nbsp;&nbsp;all_quantity_confirm | Boolean | Yes | 是否全部确认 JIT传True |
| &nbsp;&nbsp;&nbsp;channel_user_id | String | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 出参 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 是否成功 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误码 |
| &nbsp;&nbsp;&nbsp;request_no | String | Yes | 请求id |
| &nbsp;&nbsp;&nbsp;error_msg | String | Yes | 错误信息 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| PO_CONFIRM_CURRENT_NOT_ALLOW_CONFIRM | The current status of the purchase order cannot be confirmed | The current status of the purchase order cannot be confirmed,please check the status of the purchase order |
| JIT_CONSIGN_ORDER_GET_BY_NO_IS_NULL | Cannot find input order | Please check input order no |
| OPTIMISTIC_LOCKING_FAIL | The operation is too frequent. Please try again later. | The operation is too frequent. Please try again later. |
| UNKNOWN_EXCEPTION | System error, please try later | System error, please try later |
| PERMISSION_CHECK_FAILED | permission check failed | permission check failed |
| PERMISSION_CHECK_SUPPLIER_ID_FAILED | permission check failed | permission check failed |
| TIME_OUT | System error, please try later | System error, please try later |


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_ascp_po_confirmPurchaseOrder_response": {
 "result": {
 "error_msg": "采购单当前状态无法确认",
 "success": "true",
 "request_no": "23a13451",
 "error_code": "-"
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "采购单当前状态无法确认",
 "success": "true",
 "request_no": "23a13451",
 "error_code": "-"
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
      "demo": "-",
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
          "id": 4145512,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4145511,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "boolean",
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
          "paramName": "error_code",
          "demo": "-",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145513,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4145511,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "request_no",
          "demo": "23a13451",
          "required": true,
          "paramType": "1",
          "mappingValue": "request_id",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145514,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "requestNo",
          "parentId": 4145511,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "2",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"请求id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "采购单当前状态无法确认",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145515,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4145511,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4145511,
      "apiId": "303127",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "com.aidc.inbound.erp.openapi.dto.jit.WriteResult",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"出参\"}]"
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
      "demo": "-",
      "required": false,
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
          "paramName": "purchase_order_no",
          "demo": "PON123",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145504,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "purchaseOrderNo",
          "parentId": 4145503,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"采购单号\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "biz_type",
          "demo": "5110000",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145505,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizType",
          "parentId": 4145503,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"行业账套编码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "all_quantity_confirm",
          "demo": "true",
          "required": true,
          "paramType": "Boolean",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145506,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "allQuantityConfirm",
          "parentId": 4145503,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否全部确认 JIT传True\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel_user_id",
          "demo": "1234",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4145509,
          "apiId": "303127",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelUserId",
          "parentId": 4145503,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4145503,
      "apiId": "303127",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "S2",
      "serviceParamPath": "com.aidc.inbound.erp.openapi.dto.jit.PurchaseOrderConfirmRequest",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"非JIT不可使用。仅支持AE-JIT单-采购单确认。(比如: AE仓发备货单使用其他接口确认)\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.confirmPurchaseOrder\");\nrequest.addApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.confirmPurchaseOrder');\n$request->addApiParam('param0','{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.confirmPurchaseOrder\");\nrequest.AddApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.confirmPurchaseOrder')\nrequest.add_api_parameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.confirmPurchaseOrder')\nrequest.add_api_param('param0', '{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.po.confirmPurchaseOrder' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814278054' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22purchase_order_no%22%3A%22PON123%22%2C%22all_quantity_confirm%22%3A%22true%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1624,
  "complexResponseCode": "{\n  \"aliexpress_ascp_po_confirmPurchaseOrder_response\": {\n    \"result\": {\n      \"error_msg\": \"采购单当前状态无法确认\",\n      \"success\": \"true\",\n      \"request_no\": \"23a13451\",\n      \"error_code\": \"-\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"采购单当前状态无法确认\",\n    \"success\": \"true\",\n    \"request_no\": \"23a13451\",\n    \"error_code\": \"-\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1219,
    "lastModified": "2023-02-17 11:44:01",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 6127,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1219,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "The current status of the purchase order cannot be confirmed",
              "code": "PO_CONFIRM_CURRENT_NOT_ALLOW_CONFIRM",
              "data": [],
              "solution": "The current status of the purchase order cannot be confirmed,please check the status of the purchase order",
              "id": 1626
            },
            {
              "codeDesc": "Cannot find input order",
              "code": "JIT_CONSIGN_ORDER_GET_BY_NO_IS_NULL",
              "data": [],
              "solution": "Please check input order no",
              "id": 1626
            },
            {
              "codeDesc": "The operation is too frequent. Please try again later.",
              "code": "OPTIMISTIC_LOCKING_FAIL",
              "data": [],
              "solution": "The operation is too frequent. Please try again later.",
              "id": 1626
            },
            {
              "codeDesc": "System error, please try later",
              "code": "UNKNOWN_EXCEPTION",
              "data": [],
              "solution": "System error, please try later",
              "id": 1626
            },
            {
              "codeDesc": "permission check failed",
              "code": "PERMISSION_CHECK_FAILED",
              "data": [],
              "solution": "permission check failed",
              "id": 1626
            },
            {
              "codeDesc": "permission check failed",
              "code": "PERMISSION_CHECK_SUPPLIER_ID_FAILED",
              "data": [],
              "solution": "permission check failed",
              "id": 1626
            },
            {
              "codeDesc": "System error, please try later",
              "code": "TIME_OUT",
              "data": [],
              "solution": "System error, please try later",
              "id": 1626
            }
          ],
          "id": 1626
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
          "id": 1625
        },
        "title": "AE-JIT单-采购单确认",
        "path": "aliexpress.ascp.po.confirmPurchaseOrder",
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
                  "demo": "-",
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
                      "id": 4145512,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4145511,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "boolean",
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
                      "paramName": "error_code",
                      "demo": "-",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145513,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4145511,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "request_no",
                      "demo": "23a13451",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "request_id",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145514,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "requestNo",
                      "parentId": 4145511,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "2",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"请求id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "采购单当前状态无法确认",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145515,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4145511,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4145511,
                  "apiId": "303127",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "com.aidc.inbound.erp.openapi.dto.jit.WriteResult",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"出参\"}]"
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
                  "demo": "-",
                  "required": false,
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
                      "paramName": "purchase_order_no",
                      "demo": "PON123",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145504,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "purchaseOrderNo",
                      "parentId": 4145503,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"采购单号\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "biz_type",
                      "demo": "5110000",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145505,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizType",
                      "parentId": 4145503,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"行业账套编码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "all_quantity_confirm",
                      "demo": "true",
                      "required": true,
                      "paramType": "Boolean",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145506,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "allQuantityConfirm",
                      "parentId": 4145503,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否全部确认 JIT传True\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel_user_id",
                      "demo": "1234",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4145509,
                      "apiId": "303127",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelUserId",
                      "parentId": 4145503,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4145503,
                  "apiId": "303127",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "S2",
                  "serviceParamPath": "com.aidc.inbound.erp.openapi.dto.jit.PurchaseOrderConfirmRequest",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"非JIT不可使用。仅支持AE-JIT单-采购单确认。(比如: AE仓发备货单使用其他接口确认)\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.confirmPurchaseOrder\");\nrequest.addApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.confirmPurchaseOrder');\n$request->addApiParam('param0','{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.confirmPurchaseOrder\");\nrequest.AddApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.confirmPurchaseOrder')\nrequest.add_api_parameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.confirmPurchaseOrder')\nrequest.add_api_param('param0', '{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"purchase_order_no\\\":\\\"PON123\\\",\\\"all_quantity_confirm\\\":\\\"true\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.po.confirmPurchaseOrder' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814278054' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22purchase_order_no%22%3A%22PON123%22%2C%22all_quantity_confirm%22%3A%22true%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1624,
              "complexResponseCode": "{\n  \"aliexpress_ascp_po_confirmPurchaseOrder_response\": {\n    \"result\": {\n      \"error_msg\": \"采购单当前状态无法确认\",\n      \"success\": \"true\",\n      \"request_no\": \"23a13451\",\n      \"error_code\": \"-\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"采购单当前状态无法确认\",\n    \"success\": \"true\",\n    \"request_no\": \"23a13451\",\n    \"error_code\": \"-\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1624
        },
        "endpointParams": {
          "data": [],
          "id": 1625
        },
        "lastModified": "2023-02-17 11:44:01",
        "parameters": {
          "data": [
            {
              "treeId": 4145503,
              "data": [],
              "children": [
                {
                  "treeId": 4145504,
                  "data": [],
                  "children": [],
                  "name": "purchase_order_no",
                  "id": 1625,
                  "type": "String",
                  "required": true,
                  "desc": "采购单号"
                },
                {
                  "treeId": 4145505,
                  "data": [],
                  "children": [],
                  "name": "biz_type",
                  "id": 1625,
                  "type": "Number",
                  "required": true,
                  "desc": "行业账套编码"
                },
                {
                  "treeId": 4145506,
                  "data": [],
                  "children": [],
                  "name": "all_quantity_confirm",
                  "id": 1625,
                  "type": "Boolean",
                  "required": true,
                  "desc": "是否全部确认 JIT传True"
                },
                {
                  "treeId": 4145509,
                  "data": [],
                  "children": [],
                  "name": "channel_user_id",
                  "id": 1625,
                  "type": "String",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                }
              ],
              "name": "param0",
              "id": 1625,
              "type": "Object",
              "required": false,
              "desc": "非JIT不可使用。仅支持AE-JIT单-采购单确认。(比如: AE仓发备货单使用其他接口确认)"
            }
          ],
          "id": 1625
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 6127,
        "desc": "非JIT不可使用。仅支持AE-JIT单-采购单确认。(比如: AE仓发备货单使用其他接口确认)",
        "outputParameters": {
          "data": [
            {
              "treeId": 4145511,
              "data": [],
              "children": [
                {
                  "treeId": 4145512,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1627,
                  "type": "Boolean",
                  "required": true,
                  "desc": "是否成功"
                },
                {
                  "treeId": 4145513,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1627,
                  "type": "String",
                  "required": true,
                  "desc": "错误码"
                },
                {
                  "treeId": 4145514,
                  "data": [],
                  "children": [],
                  "name": "request_no",
                  "id": 1627,
                  "type": "String",
                  "required": true,
                  "desc": "请求id"
                },
                {
                  "treeId": 4145515,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 1627,
                  "type": "String",
                  "required": true,
                  "desc": "错误信息"
                }
              ],
              "name": "result",
              "id": 1627,
              "type": "Object",
              "required": true,
              "desc": "出参"
            }
          ],
          "id": 1627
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

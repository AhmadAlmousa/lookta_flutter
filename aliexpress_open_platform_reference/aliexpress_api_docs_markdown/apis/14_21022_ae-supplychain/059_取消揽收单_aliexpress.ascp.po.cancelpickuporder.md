# 取消揽收单

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.po.cancelPickupOrder`
- Method: `GET/POST`
- Doc ID: `1340`
- Latest update: 2023-07-25 10:08:06
- View count at download: 2115
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.po.cancelPickupOrder&methodType=GET%2FPOST

## Description

取消揽收单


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
| param0 | Object | Yes | demo |
| &nbsp;&nbsp;&nbsp;pickup_order_number | String | Yes | 揽收单号 |
| &nbsp;&nbsp;&nbsp;system_operate | Boolean | No | 是否系统操作 |
| &nbsp;&nbsp;&nbsp;biz_type | Number | Yes | 行业账套 AER 221000，AEG 288000 aechoice 5110000 |
| &nbsp;&nbsp;&nbsp;channel_user_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |
| &nbsp;&nbsp;&nbsp;cancel_reason | String | Yes | 取消原因 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | demo |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 是否取消成功 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误码 |
| &nbsp;&nbsp;&nbsp;error_msg | String | Yes | 错误信息 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| CANCEL_STATUS_UNAVAILABLE | Cancel failed, the current status does not support cancellation | Please check the current status of the document |
| GFS_SYSTEM_ERROR | The GFS system of the logistics department returned an error | Contact the developer of GFS application |
| SUPPLIER_IS_EMPTY | query supplier failed, please try later | Check the suppliers' IDs included in the parameters |
| CANCEL_PICKUP_ORDER_ERROR | Cancel collection order failed | System exception, please retry or contact the supply chain logistics collaboration domain |
| ISP ERROR | Third party service provider returns error | Contact the supply chain logistics collaboration domain, which will then contact the ISP |


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_ascp_po_cancelPickupOrder_response": {
 "result": {
 "error_msg": "demo",
 "success": "true",
 "error_code": "demo"
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "demo",
 "success": "true",
 "error_code": "demo"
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
      "demo": "demo",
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
          "id": 4158806,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4158805,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否取消成功\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "demo",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158807,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4158805,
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
          "paramName": "error_msg",
          "demo": "demo",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158808,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4158805,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误信息\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4158805,
      "apiId": "303328",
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
      "serviceParamPath": "com.alibaba.ascp.dto.Result",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"demo\"}]"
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
      "demo": "demo",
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
          "paramName": "pickup_order_number",
          "demo": "GF1234567",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158797,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "pickupOrderNumber",
          "parentId": 4158796,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"揽收单号\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "system_operate",
          "demo": "true",
          "required": false,
          "paramType": "Boolean",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158798,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "systemOperate",
          "parentId": 4158796,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否系统操作\"}]"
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
          "id": 4158799,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizType",
          "parentId": 4158796,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"行业账套 AER 221000，AEG 288000 aechoice 5110000\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel_user_id",
          "demo": "1234",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158800,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelUserId",
          "parentId": 4158796,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "cancel_reason",
          "demo": "订单错误",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158801,
          "apiId": "303328",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "cancelReason",
          "parentId": 4158796,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"取消原因\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4158796,
      "apiId": "303328",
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
      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.ErpPickupOrderCancelRequestDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"demo\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.cancelPickupOrder\");\nrequest.addApiParameter(\"param0\", \"{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.cancelPickupOrder');\n$request->addApiParam('param0','{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.cancelPickupOrder\");\nrequest.AddApiParameter(\"param0\", \"{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.cancelPickupOrder')\nrequest.add_api_parameter(\"param0\", \"{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.cancelPickupOrder')\nrequest.add_api_param('param0', '{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.po.cancelPickupOrder' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814329138' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22cancel_reason%22%3A%22%E8%AE%A2%E5%8D%95%E9%94%99%E8%AF%AF%22%2C%22system_operate%22%3A%22true%22%2C%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22pickup_order_number%22%3A%22GF1234567%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1844,
  "complexResponseCode": "{\n  \"aliexpress_ascp_po_cancelPickupOrder_response\": {\n    \"result\": {\n      \"error_msg\": \"demo\",\n      \"success\": \"true\",\n      \"error_code\": \"demo\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"demo\",\n    \"success\": \"true\",\n    \"error_code\": \"demo\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1340,
    "lastModified": "2023-07-25 10:08:06",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2115,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1340,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Cancel failed, the current status does not support cancellation",
              "code": "CANCEL_STATUS_UNAVAILABLE",
              "data": [],
              "solution": "Please check the current status of the document",
              "id": 1846
            },
            {
              "codeDesc": "The GFS system of the logistics department returned an error",
              "code": "GFS_SYSTEM_ERROR",
              "data": [],
              "solution": "Contact the developer of GFS application",
              "id": 1846
            },
            {
              "codeDesc": "query supplier failed, please try later",
              "code": "SUPPLIER_IS_EMPTY",
              "data": [],
              "solution": "Check the suppliers' IDs included in the parameters",
              "id": 1846
            },
            {
              "codeDesc": "Cancel collection order failed",
              "code": "CANCEL_PICKUP_ORDER_ERROR",
              "data": [],
              "solution": "System exception, please retry or contact the supply chain logistics collaboration domain",
              "id": 1846
            },
            {
              "codeDesc": "Third party service provider returns error",
              "code": "ISP ERROR",
              "data": [],
              "solution": "Contact the supply chain logistics collaboration domain, which will then contact the ISP",
              "id": 1846
            }
          ],
          "id": 1846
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
          "id": 1845
        },
        "title": "取消揽收单",
        "path": "aliexpress.ascp.po.cancelPickupOrder",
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
                  "demo": "demo",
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
                      "id": 4158806,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4158805,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否取消成功\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "demo",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158807,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4158805,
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
                      "paramName": "error_msg",
                      "demo": "demo",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158808,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4158805,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误信息\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4158805,
                  "apiId": "303328",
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
                  "serviceParamPath": "com.alibaba.ascp.dto.Result",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"demo\"}]"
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
                  "demo": "demo",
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
                      "paramName": "pickup_order_number",
                      "demo": "GF1234567",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158797,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "pickupOrderNumber",
                      "parentId": 4158796,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"揽收单号\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "system_operate",
                      "demo": "true",
                      "required": false,
                      "paramType": "Boolean",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158798,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "systemOperate",
                      "parentId": 4158796,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否系统操作\"}]"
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
                      "id": 4158799,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizType",
                      "parentId": 4158796,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"行业账套 AER 221000，AEG 288000 aechoice 5110000\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel_user_id",
                      "demo": "1234",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158800,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelUserId",
                      "parentId": 4158796,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "cancel_reason",
                      "demo": "订单错误",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158801,
                      "apiId": "303328",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "cancelReason",
                      "parentId": 4158796,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"取消原因\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4158796,
                  "apiId": "303328",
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
                  "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.ErpPickupOrderCancelRequestDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"demo\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.cancelPickupOrder\");\nrequest.addApiParameter(\"param0\", \"{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.cancelPickupOrder');\n$request->addApiParam('param0','{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.cancelPickupOrder\");\nrequest.AddApiParameter(\"param0\", \"{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.cancelPickupOrder')\nrequest.add_api_parameter(\"param0\", \"{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.cancelPickupOrder')\nrequest.add_api_param('param0', '{\\\"cancel_reason\\\":\\\"\\u8BA2\\u5355\\u9519\\u8BEF\\\",\\\"system_operate\\\":\\\"true\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"GF1234567\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.po.cancelPickupOrder' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814329138' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22cancel_reason%22%3A%22%E8%AE%A2%E5%8D%95%E9%94%99%E8%AF%AF%22%2C%22system_operate%22%3A%22true%22%2C%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22pickup_order_number%22%3A%22GF1234567%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1844,
              "complexResponseCode": "{\n  \"aliexpress_ascp_po_cancelPickupOrder_response\": {\n    \"result\": {\n      \"error_msg\": \"demo\",\n      \"success\": \"true\",\n      \"error_code\": \"demo\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"demo\",\n    \"success\": \"true\",\n    \"error_code\": \"demo\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1844
        },
        "endpointParams": {
          "data": [],
          "id": 1845
        },
        "lastModified": "2023-07-25 10:08:06",
        "parameters": {
          "data": [
            {
              "treeId": 4158796,
              "data": [],
              "children": [
                {
                  "treeId": 4158797,
                  "data": [],
                  "children": [],
                  "name": "pickup_order_number",
                  "id": 1845,
                  "type": "String",
                  "required": true,
                  "desc": "揽收单号"
                },
                {
                  "treeId": 4158798,
                  "data": [],
                  "children": [],
                  "name": "system_operate",
                  "id": 1845,
                  "type": "Boolean",
                  "required": false,
                  "desc": "是否系统操作"
                },
                {
                  "treeId": 4158799,
                  "data": [],
                  "children": [],
                  "name": "biz_type",
                  "id": 1845,
                  "type": "Number",
                  "required": true,
                  "desc": "行业账套 AER 221000，AEG 288000 aechoice 5110000"
                },
                {
                  "treeId": 4158800,
                  "data": [],
                  "children": [],
                  "name": "channel_user_id",
                  "id": 1845,
                  "type": "Number",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                },
                {
                  "treeId": 4158801,
                  "data": [],
                  "children": [],
                  "name": "cancel_reason",
                  "id": 1845,
                  "type": "String",
                  "required": true,
                  "desc": "取消原因"
                }
              ],
              "name": "param0",
              "id": 1845,
              "type": "Object",
              "required": true,
              "desc": "demo"
            }
          ],
          "id": 1845
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2115,
        "desc": "取消揽收单",
        "outputParameters": {
          "data": [
            {
              "treeId": 4158805,
              "data": [],
              "children": [
                {
                  "treeId": 4158806,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1847,
                  "type": "Boolean",
                  "required": true,
                  "desc": "是否取消成功"
                },
                {
                  "treeId": 4158807,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1847,
                  "type": "String",
                  "required": true,
                  "desc": "错误码"
                },
                {
                  "treeId": 4158808,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 1847,
                  "type": "String",
                  "required": true,
                  "desc": "错误信息"
                }
              ],
              "name": "result",
              "id": 1847,
              "type": "Object",
              "required": true,
              "desc": "demo"
            }
          ],
          "id": 1847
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

# 打印揽收面单

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.po.createPickupShippingMarkPdf`
- Method: `GET/POST`
- Doc ID: `1221`
- Latest update: 2023-02-17 11:44:44
- View count at download: 5905
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.po.createPickupShippingMarkPdf&methodType=GET%2FPOST

## Description

打印揽收面单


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
| param0 | Object | No | - |
| &nbsp;&nbsp;&nbsp;pickup_order_number | String | Yes | 揽收单号 |
| &nbsp;&nbsp;&nbsp;biz_type | Number | Yes | 业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000 |
| &nbsp;&nbsp;&nbsp;channel_user_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |
| &nbsp;&nbsp;&nbsp;size | String | No | 全托管支持尺寸: 默认只是全部打印, 不用设置size参数。半托管: 必须设置size参数，1. A4，打印货品明细；2. 100 * 100尺寸, 不包含货品明细。 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 接口出参 |
| &nbsp;&nbsp;&nbsp;data | String | Yes | 接口调用成功时返回 pdf 地址，失败是为空 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 接口调用是否成功 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误编码 |
| &nbsp;&nbsp;&nbsp;error_msg | String | Yes | 错误描述 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| PARAMS_IS_EMPTY | The input parameter cannot be empty | Check the input parameters to ensure that they are not empty |
| NOT_IN_GROUP_SELLER_ERROR | The operated order {} does not belong to the store or its associated business group, and the current store does not have permission to operate it. Please go to the 'Business Group Management' page to apply to join the business group | Please apply to join the business group on the 'Business Group Management' page |
| PERMISSION_CHECK_FAILED | Permission verification failed, please log in to the correct AE account | please log in to the correct AE account |
| SELLER_NOT_JOINED_GROUP | The ordered store has not joined the business group and does not support cross store packaging. Please apply to join the business group on the 'Business Group Management' page and then re package | Please apply to join the business group on the 'Business Group Management' page |
| SUPPLIER_IS_EMPTY | query supplier failed, please try later | Check the suppliers' IDs included in the parameters |
| PURCHASE_ORDER_QUERY_FAILED | The quantity of CO query is incorrect | Check the consign orders included in the parameters and exclude those with the status of 'cancelled', |
| QUERY_JIT_ORDER_FAILED | Failed to query JIT document | System exception, please retry or contact the supply chain logistics collaboration domain |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_ascp_po_createPickupShippingMarkPdf_response": {
 "result": {
 "error_msg": "-",
 "data": "-",
 "success": "-",
 "error_code": "-"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "-",
 "data": "-",
 "success": "-",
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
          "paramName": "data",
          "demo": "-",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158875,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4158874,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"接口调用成功时返回 pdf 地址，失败是为空\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "success",
          "demo": "-",
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158876,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4158874,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"接口调用是否成功\"}]"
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
          "id": 4158877,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4158874,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误编码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "-",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158878,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4158874,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误描述\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4158874,
      "apiId": "303330",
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
      "desc": "[{\"zh_CN\":\"接口出参\"}]"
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
          "paramName": "pickup_order_number",
          "demo": "-",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158867,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "pickupOrderNumber",
          "parentId": 4158866,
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
          "id": 4158868,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizType",
          "parentId": 4158866,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000\"}]"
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
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158871,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelUserId",
          "parentId": 4158866,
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
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "size",
          "demo": "100_100",
          "required": false,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158872,
          "apiId": "303330",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "size",
          "parentId": 4158866,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"全托管支持尺寸: 默认只是全部打印, 不用设置size参数。半托管: 必须设置size参数，1. A4，打印货品明细；2. 100 * 100尺寸, 不包含货品明细。\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4158866,
      "apiId": "303330",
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
      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.PickupShippingPrintDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"-\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.createPickupShippingMarkPdf\");\nrequest.addApiParameter(\"param0\", \"{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.createPickupShippingMarkPdf');\n$request->addApiParam('param0','{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.createPickupShippingMarkPdf\");\nrequest.AddApiParameter(\"param0\", \"{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.createPickupShippingMarkPdf')\nrequest.add_api_parameter(\"param0\", \"{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.createPickupShippingMarkPdf')\nrequest.add_api_param('param0', '{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.po.createPickupShippingMarkPdf' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814343680' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22size%22%3A%22100_100%22%2C%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22pickup_order_number%22%3A%22-%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1632,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_po_createPickupShippingMarkPdf_response\": {\n    \"result\": {\n      \"error_msg\": \"-\",\n      \"data\": \"-\",\n      \"success\": \"-\",\n      \"error_code\": \"-\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"-\",\n    \"data\": \"-\",\n    \"success\": \"-\",\n    \"error_code\": \"-\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1221,
    "lastModified": "2023-02-17 11:44:44",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 5905,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1221,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "The input parameter cannot be empty",
              "code": "PARAMS_IS_EMPTY",
              "data": [],
              "solution": "Check the input parameters to ensure that they are not empty",
              "id": 1634
            },
            {
              "codeDesc": "The operated order {} does not belong to the store or its associated business group, and the current store does not have permission to operate it. Please go to the 'Business Group Management' page to apply to join the business group",
              "code": "NOT_IN_GROUP_SELLER_ERROR",
              "data": [],
              "solution": "Please apply to join the business group on the 'Business Group Management' page",
              "id": 1634
            },
            {
              "codeDesc": "Permission verification failed, please log in to the correct AE account",
              "code": "PERMISSION_CHECK_FAILED",
              "data": [],
              "solution": "please log in to the correct AE account",
              "id": 1634
            },
            {
              "codeDesc": "The ordered store has not joined the business group and does not support cross store packaging. Please apply to join the business group on the 'Business Group Management' page and then re package",
              "code": "SELLER_NOT_JOINED_GROUP",
              "data": [],
              "solution": "Please apply to join the business group on the 'Business Group Management' page",
              "id": 1634
            },
            {
              "codeDesc": "query supplier failed, please try later",
              "code": "SUPPLIER_IS_EMPTY",
              "data": [],
              "solution": "Check the suppliers' IDs included in the parameters",
              "id": 1634
            },
            {
              "codeDesc": "The quantity of CO query is incorrect",
              "code": "PURCHASE_ORDER_QUERY_FAILED",
              "data": [],
              "solution": "Check the consign orders included in the parameters and exclude those with the status of 'cancelled',",
              "id": 1634
            },
            {
              "codeDesc": "Failed to query JIT document",
              "code": "QUERY_JIT_ORDER_FAILED",
              "data": [],
              "solution": "System exception, please retry or contact the supply chain logistics collaboration domain",
              "id": 1634
            }
          ],
          "id": 1634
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
          "id": 1633
        },
        "title": "打印揽收面单",
        "path": "aliexpress.ascp.po.createPickupShippingMarkPdf",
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
                      "paramName": "data",
                      "demo": "-",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158875,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4158874,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"接口调用成功时返回 pdf 地址，失败是为空\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "success",
                      "demo": "-",
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158876,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4158874,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"接口调用是否成功\"}]"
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
                      "id": 4158877,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4158874,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误编码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "-",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158878,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4158874,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误描述\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4158874,
                  "apiId": "303330",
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
                  "desc": "[{\"zh_CN\":\"接口出参\"}]"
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
                      "paramName": "pickup_order_number",
                      "demo": "-",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158867,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "pickupOrderNumber",
                      "parentId": 4158866,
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
                      "id": 4158868,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizType",
                      "parentId": 4158866,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000\"}]"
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
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158871,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelUserId",
                      "parentId": 4158866,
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
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "size",
                      "demo": "100_100",
                      "required": false,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158872,
                      "apiId": "303330",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "size",
                      "parentId": 4158866,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"全托管支持尺寸: 默认只是全部打印, 不用设置size参数。半托管: 必须设置size参数，1. A4，打印货品明细；2. 100 * 100尺寸, 不包含货品明细。\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4158866,
                  "apiId": "303330",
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
                  "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.PickupShippingPrintDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"-\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.createPickupShippingMarkPdf\");\nrequest.addApiParameter(\"param0\", \"{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.createPickupShippingMarkPdf');\n$request->addApiParam('param0','{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.createPickupShippingMarkPdf\");\nrequest.AddApiParameter(\"param0\", \"{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.createPickupShippingMarkPdf')\nrequest.add_api_parameter(\"param0\", \"{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.createPickupShippingMarkPdf')\nrequest.add_api_param('param0', '{\\\"size\\\":\\\"100_100\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_number\\\":\\\"-\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.po.createPickupShippingMarkPdf' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814343680' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22size%22%3A%22100_100%22%2C%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22pickup_order_number%22%3A%22-%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1632,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_po_createPickupShippingMarkPdf_response\": {\n    \"result\": {\n      \"error_msg\": \"-\",\n      \"data\": \"-\",\n      \"success\": \"-\",\n      \"error_code\": \"-\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"-\",\n    \"data\": \"-\",\n    \"success\": \"-\",\n    \"error_code\": \"-\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1632
        },
        "endpointParams": {
          "data": [],
          "id": 1633
        },
        "lastModified": "2023-02-17 11:44:44",
        "parameters": {
          "data": [
            {
              "treeId": 4158866,
              "data": [],
              "children": [
                {
                  "treeId": 4158867,
                  "data": [],
                  "children": [],
                  "name": "pickup_order_number",
                  "id": 1633,
                  "type": "String",
                  "required": true,
                  "desc": "揽收单号"
                },
                {
                  "treeId": 4158868,
                  "data": [],
                  "children": [],
                  "name": "biz_type",
                  "id": 1633,
                  "type": "Number",
                  "required": true,
                  "desc": "业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000"
                },
                {
                  "treeId": 4158871,
                  "data": [],
                  "children": [],
                  "name": "channel_user_id",
                  "id": 1633,
                  "type": "Number",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                },
                {
                  "treeId": 4158872,
                  "data": [],
                  "children": [],
                  "name": "size",
                  "id": 1633,
                  "type": "String",
                  "required": false,
                  "desc": "全托管支持尺寸: 默认只是全部打印, 不用设置size参数。半托管: 必须设置size参数，1. A4，打印货品明细；2. 100 * 100尺寸, 不包含货品明细。"
                }
              ],
              "name": "param0",
              "id": 1633,
              "type": "Object",
              "required": false,
              "desc": "-"
            }
          ],
          "id": 1633
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 5905,
        "desc": "打印揽收面单",
        "outputParameters": {
          "data": [
            {
              "treeId": 4158874,
              "data": [],
              "children": [
                {
                  "treeId": 4158875,
                  "data": [],
                  "children": [],
                  "name": "data",
                  "id": 1635,
                  "type": "String",
                  "required": true,
                  "desc": "接口调用成功时返回 pdf 地址，失败是为空"
                },
                {
                  "treeId": 4158876,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1635,
                  "type": "Boolean",
                  "required": true,
                  "desc": "接口调用是否成功"
                },
                {
                  "treeId": 4158877,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1635,
                  "type": "String",
                  "required": true,
                  "desc": "错误编码"
                },
                {
                  "treeId": 4158878,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 1635,
                  "type": "String",
                  "required": true,
                  "desc": "错误描述"
                }
              ],
              "name": "result",
              "id": 1635,
              "type": "Object",
              "required": true,
              "desc": "接口出参"
            }
          ],
          "id": 1635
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

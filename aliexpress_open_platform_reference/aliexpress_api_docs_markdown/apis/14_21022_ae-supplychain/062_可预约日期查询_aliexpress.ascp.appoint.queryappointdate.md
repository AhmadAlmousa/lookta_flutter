# 可预约日期查询

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.appoint.queryAppointDate`
- Method: `GET/POST`
- Doc ID: `1685`
- Latest update: 2024-08-16 09:15:52
- View count at download: 1216
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.appoint.queryAppointDate&methodType=GET%2FPOST

## Description

可预约日期查询
返回有产能、可预约日期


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
| param0 | Object | Yes | 入参 |
| &nbsp;&nbsp;&nbsp;biz_type | Number | Yes | 业务租户Id，全托管 场景请填写 5110000 |
| &nbsp;&nbsp;&nbsp;request_type | String | Yes | 自寄请求类型： 1-预约 2-改约 |
| &nbsp;&nbsp;&nbsp;channel_user_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |
| &nbsp;&nbsp;&nbsp;biz_order_type | String | Yes | 业务单据类型 po 采购单 co 发货单 |
| &nbsp;&nbsp;&nbsp;business_order_no_list | String[] | Yes | 发货单号 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | 预约日期 |
| &nbsp;&nbsp;&nbsp;success | String | No | 请求状态：true-成功，false-失败 |
| &nbsp;&nbsp;&nbsp;error_code | String | No | 错误码 |
| &nbsp;&nbsp;&nbsp;error_msg | String | No | 错误原因 |
| &nbsp;&nbsp;&nbsp;data | Object | No | - |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;date_list | String[] | No | 可以预约返回日期 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| SUPPLIER_IS_EMPTY | query supplier failed, please try later | Check the suppliers' IDs included in the parameters |
| ISP ERROR | Third party service provider returns error | Contact the supply chain logistics collaboration domain, which will then contact the ISP |
| CO_EMPTY | Failed to obtain associated consign order | Check the purchase orders included in the parameters and remove the shipment orders in the 'cancelled' status, |
| CHECK_ISV_AUTH_STATUS_PARAM_IS_NULL | Verify ISV authorization status parameter cannot be empty | Check the purchase orders included in the parameters and exclude those with the status of 'cancelled', |
| ISV_AUTH_STATUS_ERROR | The store to which order {} belongs has not been authorized by ERP ({}) | Check if the seller(store) has been authorized by ERP |
| SELLER_NOT_JOINED_GROUP | The ordered store has not joined the business group and does not support cross store packaging. Please apply to join the business group on the 'Business Group Management' page and then re package | Please apply to join the business group on the 'Business Group Management' page |
| NOT_IN_GROUP_SELLER_ERROR | The operated order {} does not belong to the store or its associated business group, and the current store does not have permission to operate it. Please go to the 'Business Group Management' page to apply to join the business group | Please apply to join the business group on the 'Business Group Management' page |
| ASC_QUERY_ABILITY_FAILED | Failed to query production capacity | System exception, please retry or contact the supply chain logistics collaboration domain |
| CO_QUERY_SIZE_ERROR | The quantity of CO query is incorrect | Check the consign orders included in the parameters and exclude those with the status of 'cancelled', |


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_ascp_appoint_queryAppointDate_response": {
 "result": {
 "error_msg": "系统错误",
 "data": {
 "date_list": [
 "2024-07-19",
 "2024-07-20"
 ]
 },
 "success": "true",
 "error_code": "SYSTEM_ERROR"
 }
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "系统错误",
 "data": {
 "date_list": [
 "2024-07-19",
 "2024-07-20"
 ]
 },
 "success": "true",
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
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result",
      "demo": "-",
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
          "paramName": "success",
          "demo": "true",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159016,
          "apiId": "303337",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4159015,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"请求状态：true-成功，false-失败\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "SYSTEM_ERROR",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159017,
          "apiId": "303337",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4159015,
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
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "系统错误",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159018,
          "apiId": "303337",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4159015,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误原因\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "data",
          "demo": "-",
          "required": false,
          "paramType": "4",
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
              "paramName": "date_list",
              "demo": "[\"2024-07-19\", \"2024-07-20\"]",
              "required": false,
              "paramType": "6",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4159020,
              "apiId": "303337",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "dateList",
              "parentId": 4159019,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.util.List<java.util.String>",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"可以预约返回日期\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4159019,
          "apiId": "303337",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4159015,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.appoint.ErpAppointAvailableDateDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"-\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4159015,
      "apiId": "303337",
      "docVisible": false,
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
      "desc": "[{\"zh_CN\":\"预约日期\"}]"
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
          "id": 4159007,
          "apiId": "303337",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizType",
          "parentId": 4159006,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"业务租户Id，全托管 场景请填写 5110000\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "request_type",
          "demo": "1",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159008,
          "apiId": "303337",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "requestType",
          "parentId": 4159006,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"自寄请求类型： 1-预约 2-改约\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "channel_user_id",
          "demo": "-",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159009,
          "apiId": "303337",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelUserId",
          "parentId": 4159006,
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
          "paramName": "biz_order_type",
          "demo": "CO",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159010,
          "apiId": "303337",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizOrderType",
          "parentId": 4159006,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"业务单据类型 po 采购单 co 发货单\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "business_order_no_list",
          "demo": "[\"IOCN001\"]",
          "required": true,
          "paramType": "String[]",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4159013,
          "apiId": "303337",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "businessOrderNoList",
          "parentId": 4159006,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.util.List<java.util.String>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"发货单号\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4159006,
      "apiId": "303337",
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
      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.appoint.ErpAppointDateQueryDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"入参\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.appoint.queryAppointDate\");\nrequest.addApiParameter(\"param0\", \"{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.appoint.queryAppointDate');\n$request->addApiParam('param0','{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.appoint.queryAppointDate\");\nrequest.AddApiParameter(\"param0\", \"{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.appoint.queryAppointDate')\nrequest.add_api_parameter(\"param0\", \"{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.appoint.queryAppointDate')\nrequest.add_api_param('param0', '{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.appoint.queryAppointDate' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814332261' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22request_type%22%3A%221%22%2C%22channel_user_id%22%3A%22-%22%2C%22biz_order_type%22%3A%22CO%22%2C%22biz_type%22%3A%225110000%22%2C%22business_order_no_list%22%3A%5B%22%5B%5C%22IOCN001%5C%22%5D%22%2C%22%5B%5C%22IOCN001%5C%22%5D%22%5D%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2434,
  "complexResponseCode": "{\n  \"aliexpress_ascp_appoint_queryAppointDate_response\": {\n    \"result\": {\n      \"error_msg\": \"系统错误\",\n      \"data\": {\n        \"date_list\": [\n          \"2024-07-19\",\n          \"2024-07-20\"\n        ]\n      },\n      \"success\": \"true\",\n      \"error_code\": \"SYSTEM_ERROR\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"系统错误\",\n    \"data\": {\n      \"date_list\": [\n        \"2024-07-19\",\n        \"2024-07-20\"\n      ]\n    },\n    \"success\": \"true\",\n    \"error_code\": \"SYSTEM_ERROR\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1685,
    "lastModified": "2024-08-16 09:15:52",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1216,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1685,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "query supplier failed, please try later",
              "code": "SUPPLIER_IS_EMPTY",
              "data": [],
              "solution": "Check the suppliers' IDs included in the parameters",
              "id": 2436
            },
            {
              "codeDesc": "Third party service provider returns error",
              "code": "ISP ERROR",
              "data": [],
              "solution": "Contact the supply chain logistics collaboration domain, which will then contact the ISP",
              "id": 2436
            },
            {
              "codeDesc": "Failed to obtain associated consign order",
              "code": "CO_EMPTY",
              "data": [],
              "solution": "Check the purchase orders included in the parameters and remove the shipment orders in the 'cancelled' status,",
              "id": 2436
            },
            {
              "codeDesc": "Verify ISV authorization status parameter cannot be empty",
              "code": "CHECK_ISV_AUTH_STATUS_PARAM_IS_NULL",
              "data": [],
              "solution": "Check the purchase orders included in the parameters and exclude those with the status of 'cancelled',",
              "id": 2436
            },
            {
              "codeDesc": "The store to which order {} belongs has not been authorized by ERP ({})",
              "code": "ISV_AUTH_STATUS_ERROR",
              "data": [],
              "solution": "Check if the seller(store) has been authorized by ERP",
              "id": 2436
            },
            {
              "codeDesc": "The ordered store has not joined the business group and does not support cross store packaging. Please apply to join the business group on the 'Business Group Management' page and then re package",
              "code": "SELLER_NOT_JOINED_GROUP",
              "data": [],
              "solution": "Please apply to join the business group on the 'Business Group Management' page",
              "id": 2436
            },
            {
              "codeDesc": "The operated order {} does not belong to the store or its associated business group, and the current store does not have permission to operate it. Please go to the 'Business Group Management' page to apply to join the business group",
              "code": "NOT_IN_GROUP_SELLER_ERROR",
              "data": [],
              "solution": "Please apply to join the business group on the 'Business Group Management' page",
              "id": 2436
            },
            {
              "codeDesc": "Failed to query production capacity",
              "code": "ASC_QUERY_ABILITY_FAILED",
              "data": [],
              "solution": "System exception, please retry or contact the supply chain logistics collaboration domain",
              "id": 2436
            },
            {
              "codeDesc": "The quantity of CO query is incorrect",
              "code": "CO_QUERY_SIZE_ERROR",
              "data": [],
              "solution": "Check the consign orders included in the parameters and exclude those with the status of 'cancelled',",
              "id": 2436
            }
          ],
          "id": 2436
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
          "id": 2435
        },
        "title": "可预约日期查询",
        "path": "aliexpress.ascp.appoint.queryAppointDate",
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
                  "demo": "-",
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
                      "paramName": "success",
                      "demo": "true",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159016,
                      "apiId": "303337",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4159015,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"请求状态：true-成功，false-失败\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "SYSTEM_ERROR",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159017,
                      "apiId": "303337",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4159015,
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
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "系统错误",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159018,
                      "apiId": "303337",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4159015,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误原因\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "data",
                      "demo": "-",
                      "required": false,
                      "paramType": "4",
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
                          "paramName": "date_list",
                          "demo": "[\"2024-07-19\", \"2024-07-20\"]",
                          "required": false,
                          "paramType": "6",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4159020,
                          "apiId": "303337",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "dateList",
                          "parentId": 4159019,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.util.List<java.util.String>",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"可以预约返回日期\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4159019,
                      "apiId": "303337",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4159015,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.appoint.ErpAppointAvailableDateDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"-\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4159015,
                  "apiId": "303337",
                  "docVisible": false,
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
                  "desc": "[{\"zh_CN\":\"预约日期\"}]"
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
                      "id": 4159007,
                      "apiId": "303337",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizType",
                      "parentId": 4159006,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"业务租户Id，全托管 场景请填写 5110000\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "request_type",
                      "demo": "1",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159008,
                      "apiId": "303337",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "requestType",
                      "parentId": 4159006,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"自寄请求类型： 1-预约 2-改约\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "channel_user_id",
                      "demo": "-",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159009,
                      "apiId": "303337",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelUserId",
                      "parentId": 4159006,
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
                      "paramName": "biz_order_type",
                      "demo": "CO",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159010,
                      "apiId": "303337",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizOrderType",
                      "parentId": 4159006,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"业务单据类型 po 采购单 co 发货单\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "business_order_no_list",
                      "demo": "[\"IOCN001\"]",
                      "required": true,
                      "paramType": "String[]",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4159013,
                      "apiId": "303337",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "businessOrderNoList",
                      "parentId": 4159006,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.util.List<java.util.String>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"发货单号\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4159006,
                  "apiId": "303337",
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
                  "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.appoint.ErpAppointDateQueryDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"入参\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.appoint.queryAppointDate\");\nrequest.addApiParameter(\"param0\", \"{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.appoint.queryAppointDate');\n$request->addApiParam('param0','{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.appoint.queryAppointDate\");\nrequest.AddApiParameter(\"param0\", \"{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.appoint.queryAppointDate')\nrequest.add_api_parameter(\"param0\", \"{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.appoint.queryAppointDate')\nrequest.add_api_param('param0', '{\\\"request_type\\\":\\\"1\\\",\\\"channel_user_id\\\":\\\"-\\\",\\\"biz_order_type\\\":\\\"CO\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"business_order_no_list\\\":[\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\",\\\"[\\\\\\\"IOCN001\\\\\\\"]\\\"]}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.appoint.queryAppointDate' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814332261' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22request_type%22%3A%221%22%2C%22channel_user_id%22%3A%22-%22%2C%22biz_order_type%22%3A%22CO%22%2C%22biz_type%22%3A%225110000%22%2C%22business_order_no_list%22%3A%5B%22%5B%5C%22IOCN001%5C%22%5D%22%2C%22%5B%5C%22IOCN001%5C%22%5D%22%5D%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2434,
              "complexResponseCode": "{\n  \"aliexpress_ascp_appoint_queryAppointDate_response\": {\n    \"result\": {\n      \"error_msg\": \"系统错误\",\n      \"data\": {\n        \"date_list\": [\n          \"2024-07-19\",\n          \"2024-07-20\"\n        ]\n      },\n      \"success\": \"true\",\n      \"error_code\": \"SYSTEM_ERROR\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"系统错误\",\n    \"data\": {\n      \"date_list\": [\n        \"2024-07-19\",\n        \"2024-07-20\"\n      ]\n    },\n    \"success\": \"true\",\n    \"error_code\": \"SYSTEM_ERROR\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2434
        },
        "endpointParams": {
          "data": [],
          "id": 2435
        },
        "lastModified": "2024-08-16 09:15:52",
        "parameters": {
          "data": [
            {
              "treeId": 4159006,
              "data": [],
              "children": [
                {
                  "treeId": 4159007,
                  "data": [],
                  "children": [],
                  "name": "biz_type",
                  "id": 2435,
                  "type": "Number",
                  "required": true,
                  "desc": "业务租户Id，全托管 场景请填写 5110000"
                },
                {
                  "treeId": 4159008,
                  "data": [],
                  "children": [],
                  "name": "request_type",
                  "id": 2435,
                  "type": "String",
                  "required": true,
                  "desc": "自寄请求类型： 1-预约 2-改约"
                },
                {
                  "treeId": 4159009,
                  "data": [],
                  "children": [],
                  "name": "channel_user_id",
                  "id": 2435,
                  "type": "Number",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                },
                {
                  "treeId": 4159010,
                  "data": [],
                  "children": [],
                  "name": "biz_order_type",
                  "id": 2435,
                  "type": "String",
                  "required": true,
                  "desc": "业务单据类型 po 采购单 co 发货单"
                },
                {
                  "treeId": 4159013,
                  "data": [],
                  "children": [],
                  "name": "business_order_no_list",
                  "id": 2435,
                  "type": "String[]",
                  "required": true,
                  "desc": "发货单号"
                }
              ],
              "name": "param0",
              "id": 2435,
              "type": "Object",
              "required": true,
              "desc": "入参"
            }
          ],
          "id": 2435
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1216,
        "desc": "可预约日期查询\n返回有产能、可预约日期",
        "outputParameters": {
          "data": [
            {
              "treeId": 4159015,
              "data": [],
              "children": [
                {
                  "treeId": 4159016,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 2437,
                  "type": "String",
                  "required": false,
                  "desc": "请求状态：true-成功，false-失败"
                },
                {
                  "treeId": 4159017,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 2437,
                  "type": "String",
                  "required": false,
                  "desc": "错误码"
                },
                {
                  "treeId": 4159018,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 2437,
                  "type": "String",
                  "required": false,
                  "desc": "错误原因"
                },
                {
                  "treeId": 4159019,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4159020,
                      "data": [],
                      "children": [],
                      "name": "date_list",
                      "id": 2437,
                      "type": "String[]",
                      "required": false,
                      "desc": "可以预约返回日期"
                    }
                  ],
                  "name": "data",
                  "id": 2437,
                  "type": "Object",
                  "required": false,
                  "desc": "-"
                }
              ],
              "name": "result",
              "id": 2437,
              "type": "Object",
              "required": false,
              "desc": "预约日期"
            }
          ],
          "id": 2437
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

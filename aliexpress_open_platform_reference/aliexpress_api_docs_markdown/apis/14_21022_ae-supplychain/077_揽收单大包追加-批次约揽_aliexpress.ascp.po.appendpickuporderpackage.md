# 揽收单大包追加(批次约揽)

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.po.appendPickupOrderPackage`
- Method: `GET/POST`
- Doc ID: `1753`
- Latest update: 2024-12-14 12:29:14
- View count at download: 819
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.po.appendPickupOrderPackage&methodType=GET%2FPOST

## Description

给批次约揽的揽收单进行箱数(大包)追加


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
| param0 | Object | Yes | - |
| &nbsp;&nbsp;&nbsp;pickup_order_code | String | Yes | 揽收单号 |
| &nbsp;&nbsp;&nbsp;package_num | String | Yes | 追加大包数量,单次<30,总量小于50. |
| &nbsp;&nbsp;&nbsp;biz_type | Number | Yes | 业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000,具体可咨询业务 |
| &nbsp;&nbsp;&nbsp;channel_user_id | String | Yes | 渠道seller id(可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | 结果 |
| &nbsp;&nbsp;&nbsp;data | Object | No | 返回结果数据 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;pickup_order_code | String | No | 揽收单号 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;package_order_codes | String[] | No | 新增大包号列表 |
| &nbsp;&nbsp;&nbsp;error_code | String | No | 异常错误码 |
| &nbsp;&nbsp;&nbsp;error_msg | String | No | 异常错误信息 |
| &nbsp;&nbsp;&nbsp;request_no | String | No | 请求request编码-用于排查问题 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| STATUS_IS_NOT_ALLOWED | Unsupported state: {0} | The current status does not support this operation. Please check the document status |
| GFS_APPEND_MAIL_NO_NOTIFY_FAILED | The GFS system of the logistics department returned an error | Contact the developer of GFS application |
| GFS_SYSTEM_ERROR | The GFS system of the logistics department returned an error | Contact the developer of GFS application |
| APPEND_PACKAGE_NUM_LESS_THAN_ONE | At least one additional large package must be added | Please check the packageNum in the parameter, its value must be greater than or equal to 1 |
| PICK_UP_ORDER_INFO_NOTIFY_FAILED | Collection order information forecast failed | System exception, please retry or contact the supply chain logistics collaboration domain |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_ascp_po_appendPickupOrderPackage_response": {
 "result": {
 "error_msg": "追加大包失败/该大包非批次揽单据,不可追加",
 "data": {
 "pickup_order_code": "PUOXXXX",
 "package_order_codes": [
 "PUOXXXX001",
 "PUOXXXX002"
 ]
 },
 "request_no": "20201020012001",
 "error_code": "PARAM_INVALID"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "追加大包失败/该大包非批次揽单据,不可追加",
 "data": {
 "pickup_order_code": "PUOXXXX",
 "package_order_codes": [
 "PUOXXXX001",
 "PUOXXXX002"
 ]
 },
 "request_no": "20201020012001",
 "error_code": "PARAM_INVALID"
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
              "serviceParamType": "1",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "pickup_order_code",
              "demo": "PUOXXXX",
              "required": false,
              "paramType": "1",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4158922,
              "apiId": "303333",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "pickupOrderCode",
              "parentId": 4158921,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"揽收单号\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "3",
              "hitLog": false,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "package_order_codes",
              "demo": "[\"PUOXXXX001\",\"PUOXXXX002\"]",
              "required": false,
              "paramType": "6",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4158923,
              "apiId": "303333",
              "docVisible": false,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "packageOrderNos",
              "parentId": 4158921,
              "dataSecurityLevel": "S2",
              "serviceParamPath": "java.util.List<java.lang.String>",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"新增大包号列表\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4158921,
          "apiId": "303333",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4158920,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.pickup.dto.pickup.PickupOrderAppendedDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"返回结果数据\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "PARAM_INVALID",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158924,
          "apiId": "303333",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4158920,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"异常错误码\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "追加大包失败/该大包非批次揽单据,不可追加",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158925,
          "apiId": "303333",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4158920,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"异常错误信息\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "request_no",
          "demo": "20201020012001",
          "required": false,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158926,
          "apiId": "303333",
          "docVisible": false,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "requestNo",
          "parentId": 4158920,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"请求request编码-用于排查问题\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4158920,
      "apiId": "303333",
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
      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.result.WriteResult",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"结果\"}]"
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
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "pickup_order_code",
          "demo": "PUOXXXXXX",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158913,
          "apiId": "303333",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "pickupOrderCode",
          "parentId": 4158912,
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
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "package_num",
          "demo": "1",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4158914,
          "apiId": "303333",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "packageNum",
          "parentId": 4158912,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"追加大包数量,单次<30,总量小于50.\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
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
          "id": 4158916,
          "apiId": "303333",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizType",
          "parentId": 4158912,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000,具体可咨询业务\"}]"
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
          "id": 4158918,
          "apiId": "303333",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelUserId",
          "parentId": 4158912,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"渠道seller id(可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4158912,
      "apiId": "303333",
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
      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.pickup.PickupOrderAppendedRequest",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"-\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.appendPickupOrderPackage\");\nrequest.addApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.appendPickupOrderPackage');\n$request->addApiParam('param0','{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.appendPickupOrderPackage\");\nrequest.AddApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.appendPickupOrderPackage')\nrequest.add_api_parameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.appendPickupOrderPackage')\nrequest.add_api_param('param0', '{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.ascp.po.appendPickupOrderPackage' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814350225' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22pickup_order_code%22%3A%22PUOXXXXXX%22%2C%22package_num%22%3A%221%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 2562,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_po_appendPickupOrderPackage_response\": {\n    \"result\": {\n      \"error_msg\": \"追加大包失败/该大包非批次揽单据,不可追加\",\n      \"data\": {\n        \"pickup_order_code\": \"PUOXXXX\",\n        \"package_order_codes\": [\n          \"PUOXXXX001\",\n          \"PUOXXXX002\"\n        ]\n      },\n      \"request_no\": \"20201020012001\",\n      \"error_code\": \"PARAM_INVALID\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"追加大包失败/该大包非批次揽单据,不可追加\",\n    \"data\": {\n      \"pickup_order_code\": \"PUOXXXX\",\n      \"package_order_codes\": [\n        \"PUOXXXX001\",\n        \"PUOXXXX002\"\n      ]\n    },\n    \"request_no\": \"20201020012001\",\n    \"error_code\": \"PARAM_INVALID\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1753,
    "lastModified": "2024-12-14 12:29:14",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 819,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1753,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Unsupported state: {0}",
              "code": "STATUS_IS_NOT_ALLOWED",
              "data": [],
              "solution": "The current status does not support this operation. Please check the document status",
              "id": 2564
            },
            {
              "codeDesc": "The GFS system of the logistics department returned an error",
              "code": "GFS_APPEND_MAIL_NO_NOTIFY_FAILED",
              "data": [],
              "solution": "Contact the developer of GFS application",
              "id": 2564
            },
            {
              "codeDesc": "The GFS system of the logistics department returned an error",
              "code": "GFS_SYSTEM_ERROR",
              "data": [],
              "solution": "Contact the developer of GFS application",
              "id": 2564
            },
            {
              "codeDesc": "At least one additional large package must be added",
              "code": "APPEND_PACKAGE_NUM_LESS_THAN_ONE",
              "data": [],
              "solution": "Please check the packageNum in the parameter, its value must be greater than or equal to 1",
              "id": 2564
            },
            {
              "codeDesc": "Collection order information forecast failed",
              "code": "PICK_UP_ORDER_INFO_NOTIFY_FAILED",
              "data": [],
              "solution": "System exception, please retry or contact the supply chain logistics collaboration domain",
              "id": 2564
            }
          ],
          "id": 2564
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
          "id": 2563
        },
        "title": "揽收单大包追加(批次约揽)",
        "path": "aliexpress.ascp.po.appendPickupOrderPackage",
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
                          "serviceParamType": "1",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "pickup_order_code",
                          "demo": "PUOXXXX",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4158922,
                          "apiId": "303333",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "pickupOrderCode",
                          "parentId": 4158921,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"揽收单号\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "3",
                          "hitLog": false,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "package_order_codes",
                          "demo": "[\"PUOXXXX001\",\"PUOXXXX002\"]",
                          "required": false,
                          "paramType": "6",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4158923,
                          "apiId": "303333",
                          "docVisible": false,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "packageOrderNos",
                          "parentId": 4158921,
                          "dataSecurityLevel": "S2",
                          "serviceParamPath": "java.util.List<java.lang.String>",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"新增大包号列表\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4158921,
                      "apiId": "303333",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4158920,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.pickup.dto.pickup.PickupOrderAppendedDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"返回结果数据\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "PARAM_INVALID",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158924,
                      "apiId": "303333",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4158920,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"异常错误码\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "追加大包失败/该大包非批次揽单据,不可追加",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158925,
                      "apiId": "303333",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4158920,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"异常错误信息\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "request_no",
                      "demo": "20201020012001",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158926,
                      "apiId": "303333",
                      "docVisible": false,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "requestNo",
                      "parentId": 4158920,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"请求request编码-用于排查问题\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4158920,
                  "apiId": "303333",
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
                  "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.result.WriteResult",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"结果\"}]"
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
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "pickup_order_code",
                      "demo": "PUOXXXXXX",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158913,
                      "apiId": "303333",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "pickupOrderCode",
                      "parentId": 4158912,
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
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "package_num",
                      "demo": "1",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4158914,
                      "apiId": "303333",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "packageNum",
                      "parentId": 4158912,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"追加大包数量,单次<30,总量小于50.\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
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
                      "id": 4158916,
                      "apiId": "303333",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizType",
                      "parentId": 4158912,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000,具体可咨询业务\"}]"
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
                      "id": 4158918,
                      "apiId": "303333",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelUserId",
                      "parentId": 4158912,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"渠道seller id(可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4158912,
                  "apiId": "303333",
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
                  "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.pickup.PickupOrderAppendedRequest",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"-\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.appendPickupOrderPackage\");\nrequest.addApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.appendPickupOrderPackage');\n$request->addApiParam('param0','{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.appendPickupOrderPackage\");\nrequest.AddApiParameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.appendPickupOrderPackage')\nrequest.add_api_parameter(\"param0\", \"{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.appendPickupOrderPackage')\nrequest.add_api_param('param0', '{\\\"channel_user_id\\\":\\\"1234\\\",\\\"biz_type\\\":\\\"5110000\\\",\\\"pickup_order_code\\\":\\\"PUOXXXXXX\\\",\\\"package_num\\\":\\\"1\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.ascp.po.appendPickupOrderPackage' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814350225' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param0=%7B%22channel_user_id%22%3A%221234%22%2C%22biz_type%22%3A%225110000%22%2C%22pickup_order_code%22%3A%22PUOXXXXXX%22%2C%22package_num%22%3A%221%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 2562,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_po_appendPickupOrderPackage_response\": {\n    \"result\": {\n      \"error_msg\": \"追加大包失败/该大包非批次揽单据,不可追加\",\n      \"data\": {\n        \"pickup_order_code\": \"PUOXXXX\",\n        \"package_order_codes\": [\n          \"PUOXXXX001\",\n          \"PUOXXXX002\"\n        ]\n      },\n      \"request_no\": \"20201020012001\",\n      \"error_code\": \"PARAM_INVALID\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"追加大包失败/该大包非批次揽单据,不可追加\",\n    \"data\": {\n      \"pickup_order_code\": \"PUOXXXX\",\n      \"package_order_codes\": [\n        \"PUOXXXX001\",\n        \"PUOXXXX002\"\n      ]\n    },\n    \"request_no\": \"20201020012001\",\n    \"error_code\": \"PARAM_INVALID\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 2562
        },
        "endpointParams": {
          "data": [],
          "id": 2563
        },
        "lastModified": "2024-12-14 12:29:14",
        "parameters": {
          "data": [
            {
              "treeId": 4158912,
              "data": [],
              "children": [
                {
                  "treeId": 4158913,
                  "data": [],
                  "children": [],
                  "name": "pickup_order_code",
                  "id": 2563,
                  "type": "String",
                  "required": true,
                  "desc": "揽收单号"
                },
                {
                  "treeId": 4158914,
                  "data": [],
                  "children": [],
                  "name": "package_num",
                  "id": 2563,
                  "type": "String",
                  "required": true,
                  "desc": "追加大包数量,单次<30,总量小于50."
                },
                {
                  "treeId": 4158916,
                  "data": [],
                  "children": [],
                  "name": "biz_type",
                  "id": 2563,
                  "type": "Number",
                  "required": true,
                  "desc": "业务租户Id，全托管 场景请填写 5110000, choice2.0(AEG)场景填: 288000,具体可咨询业务"
                },
                {
                  "treeId": 4158918,
                  "data": [],
                  "children": [],
                  "name": "channel_user_id",
                  "id": 2563,
                  "type": "String",
                  "required": true,
                  "desc": "渠道seller id(可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                }
              ],
              "name": "param0",
              "id": 2563,
              "type": "Object",
              "required": true,
              "desc": "-"
            }
          ],
          "id": 2563
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 819,
        "desc": "给批次约揽的揽收单进行箱数(大包)追加",
        "outputParameters": {
          "data": [
            {
              "treeId": 4158920,
              "data": [],
              "children": [
                {
                  "treeId": 4158921,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4158922,
                      "data": [],
                      "children": [],
                      "name": "pickup_order_code",
                      "id": 2565,
                      "type": "String",
                      "required": false,
                      "desc": "揽收单号"
                    },
                    {
                      "treeId": 4158923,
                      "data": [],
                      "children": [],
                      "name": "package_order_codes",
                      "id": 2565,
                      "type": "String[]",
                      "required": false,
                      "desc": "新增大包号列表"
                    }
                  ],
                  "name": "data",
                  "id": 2565,
                  "type": "Object",
                  "required": false,
                  "desc": "返回结果数据"
                },
                {
                  "treeId": 4158924,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 2565,
                  "type": "String",
                  "required": false,
                  "desc": "异常错误码"
                },
                {
                  "treeId": 4158925,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 2565,
                  "type": "String",
                  "required": false,
                  "desc": "异常错误信息"
                },
                {
                  "treeId": 4158926,
                  "data": [],
                  "children": [],
                  "name": "request_no",
                  "id": 2565,
                  "type": "String",
                  "required": false,
                  "desc": "请求request编码-用于排查问题"
                }
              ],
              "name": "result",
              "id": 2565,
              "type": "Object",
              "required": false,
              "desc": "结果"
            }
          ],
          "id": 2565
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

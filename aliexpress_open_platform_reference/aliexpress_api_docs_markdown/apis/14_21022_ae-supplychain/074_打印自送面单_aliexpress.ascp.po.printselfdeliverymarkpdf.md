# 打印自送面单

- Category: AE-SupplyChain (21022)
- Path: `aliexpress.ascp.po.printSelfDeliveryMarkPdf`
- Method: `get`
- Doc ID: `1280`
- Latest update: 2023-04-27 13:59:39
- View count at download: 4010
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21022&path=aliexpress.ascp.po.printSelfDeliveryMarkPdf&methodType=get

## Description

打印自送面单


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
| param0 | Object | Yes | 略 |
| &nbsp;&nbsp;&nbsp;self_delivery_no | String | Yes | 自送面单号,通过此接口获取：aliexpress.ascp.po.selfdelivery |
| &nbsp;&nbsp;&nbsp;total_box_cnt | Number | No | 打印箱数，[1-99]之间 |
| &nbsp;&nbsp;&nbsp;biz_type | Number | Yes | 行业账套 aechoice全托管:5110000，AEG:288000 |
| &nbsp;&nbsp;&nbsp;channel_user_id | Number | Yes | 渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id |
| &nbsp;&nbsp;&nbsp;print_size | String | Yes | 打印尺寸枚举值："A4","100_100" |
| &nbsp;&nbsp;&nbsp;print_mode | Number | No | 打印模式枚举值（1-"只打印唛头", 2-"打印全部信息"），当前仅100_100支持选择打印模式，默认只打印唛头 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | 略 |
| &nbsp;&nbsp;&nbsp;data | String | Yes | pdf地址 |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 略 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 略 |
| &nbsp;&nbsp;&nbsp;error_msg | String | Yes | 略 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| WAREHOUSE_CODE_NOT_EXISTS | The destination warehouse information does not exist | Please check the warehouse code to ensure its legality and validity |
| REQUEST_PARAMS_IS_ILLEGAL | Contains illegal input parameters | 请检查输入参数（快递单号/物流服务商/车牌号） |
| NOT_FIND_PO_BY_SELF_DELIVERY | Search for the purchase orders included in the self shipping order number, and the search result is empty | Please check the self delivery tracking number to ensure its legality and validity |
| SELF_DELIVERY_NO_NULL | Self delivery tracking number cannot be empty | Please check the self shipping number in the reference to ensure it cannot be empty |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_ascp_po_printSelfDeliveryMarkPdf_response": {
 "result": {
 "error_msg": "略",
 "data": "\"https://1234.pdf\"",
 "success": "略",
 "error_code": "略"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "略",
 "data": "\"https://1234.pdf\"",
 "success": "略",
 "error_code": "略"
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
      "demo": "略",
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
          "demo": "\"https://1234.pdf\"",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165723,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "data",
          "parentId": 4165722,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"pdf地址\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "success",
          "demo": "略",
          "required": true,
          "paramType": "3",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165724,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4165722,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"略\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "略",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165725,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4165722,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"略\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_msg",
          "demo": "略",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165726,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 4165722,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"略\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4165722,
      "apiId": "303438",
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
      "desc": "[{\"zh_CN\":\"略\"}]"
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
      "demo": "略",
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
          "paramName": "self_delivery_no",
          "demo": "\"ZJ123456\"",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165714,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "selfDeliveryNo",
          "parentId": 4165713,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"自送面单号,通过此接口获取：aliexpress.ascp.po.selfdelivery\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "total_box_cnt",
          "demo": "1",
          "required": false,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165715,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "totalBoxCnt",
          "parentId": 4165713,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"打印箱数，[1-99]之间\"}]"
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
          "id": 4165716,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "bizType",
          "parentId": 4165713,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"行业账套 aechoice全托管:5110000，AEG:288000 \"}]"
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
          "id": 4165717,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "channelUserId",
          "parentId": 4165713,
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
          "paramName": "print_size",
          "demo": "\"100_100\"",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165718,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "printSize",
          "parentId": 4165713,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"打印尺寸枚举值：\\\"A4\\\",\\\"100_100\\\"\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "print_mode",
          "demo": "1",
          "required": false,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4165728,
          "apiId": "303438",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "printMode",
          "parentId": 4165713,
          "dataSecurityLevel": "S2",
          "serviceParamPath": "java.lang.Integer",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"打印模式枚举值（1-\\\"只打印唛头\\\", 2-\\\"打印全部信息\\\"），当前仅100_100支持选择打印模式，默认只打印唛头\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4165713,
      "apiId": "303438",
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
      "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.selfdelivery.ErpSelfDeliveryPrintDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"略\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.printSelfDeliveryMarkPdf\");\nrequest.setHttpMethod(\"GET\");\nrequest.addApiParameter(\"param0\", \"{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.printSelfDeliveryMarkPdf','GET');\n$request->addApiParam('param0','{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.printSelfDeliveryMarkPdf\");\nrequest.SetHttpMethod(\"GET\");\nrequest.AddApiParameter(\"param0\", \"{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.printSelfDeliveryMarkPdf','GET')\nrequest.add_api_parameter(\"param0\", \"{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.printSelfDeliveryMarkPdf','GET')\nrequest.add_api_param('param0', '{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X GET url + 'aliexpress.ascp.po.printSelfDeliveryMarkPdf?timestamp=1782814346193&app_key=12345678&sign_method=sha256&sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC&access_token=37c66819338b4562e17675b8c5c4dbd0&param0=%7B%22self_delivery_no%22%3A%22%5C%22ZJ123456%5C%22%22%2C%22channel_user_id%22%3A%221234%22%2C%22print_size%22%3A%22%5C%22100_100%5C%22%22%2C%22print_mode%22%3A%221%22%2C%22total_box_cnt%22%3A%221%22%2C%22biz_type%22%3A%225110000%22%7D'",
      "lang": "CURL"
    }
  ],
  "id": 1728,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_po_printSelfDeliveryMarkPdf_response\": {\n    \"result\": {\n      \"error_msg\": \"略\",\n      \"data\": \"\\\"https://1234.pdf\\\"\",\n      \"success\": \"略\",\n      \"error_code\": \"略\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"略\",\n    \"data\": \"\\\"https://1234.pdf\\\"\",\n    \"success\": \"略\",\n    \"error_code\": \"略\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1280,
    "lastModified": "2023-04-27 13:59:39",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 4010,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "get",
        "docId": 1280,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "The destination warehouse information does not exist",
              "code": "WAREHOUSE_CODE_NOT_EXISTS",
              "data": [],
              "solution": "Please check the warehouse code to ensure its legality and validity",
              "id": 1730
            },
            {
              "codeDesc": "Contains illegal input parameters",
              "code": "REQUEST_PARAMS_IS_ILLEGAL",
              "data": [],
              "solution": "请检查输入参数（快递单号/物流服务商/车牌号）",
              "id": 1730
            },
            {
              "codeDesc": "Search for the purchase orders included in the self shipping order number, and the search result is empty",
              "code": "NOT_FIND_PO_BY_SELF_DELIVERY",
              "data": [],
              "solution": "Please check the self delivery tracking number to ensure its legality and validity",
              "id": 1730
            },
            {
              "codeDesc": "Self delivery tracking number cannot be empty",
              "code": "SELF_DELIVERY_NO_NULL",
              "data": [],
              "solution": "Please check the self shipping number in the reference to ensure it cannot be empty",
              "id": 1730
            }
          ],
          "id": 1730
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
          "id": 1729
        },
        "title": "打印自送面单",
        "path": "aliexpress.ascp.po.printSelfDeliveryMarkPdf",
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
                  "demo": "略",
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
                      "demo": "\"https://1234.pdf\"",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165723,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "data",
                      "parentId": 4165722,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"pdf地址\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "success",
                      "demo": "略",
                      "required": true,
                      "paramType": "3",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165724,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4165722,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"略\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "略",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165725,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4165722,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"略\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_msg",
                      "demo": "略",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165726,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 4165722,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"略\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4165722,
                  "apiId": "303438",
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
                  "desc": "[{\"zh_CN\":\"略\"}]"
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
                  "demo": "略",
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
                      "paramName": "self_delivery_no",
                      "demo": "\"ZJ123456\"",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165714,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "selfDeliveryNo",
                      "parentId": 4165713,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"自送面单号,通过此接口获取：aliexpress.ascp.po.selfdelivery\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "total_box_cnt",
                      "demo": "1",
                      "required": false,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165715,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "totalBoxCnt",
                      "parentId": 4165713,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"打印箱数，[1-99]之间\"}]"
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
                      "id": 4165716,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "bizType",
                      "parentId": 4165713,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"行业账套 aechoice全托管:5110000，AEG:288000 \"}]"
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
                      "id": 4165717,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "channelUserId",
                      "parentId": 4165713,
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
                      "paramName": "print_size",
                      "demo": "\"100_100\"",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165718,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "printSize",
                      "parentId": 4165713,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"打印尺寸枚举值：\\\"A4\\\",\\\"100_100\\\"\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "print_mode",
                      "demo": "1",
                      "required": false,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4165728,
                      "apiId": "303438",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "printMode",
                      "parentId": 4165713,
                      "dataSecurityLevel": "S2",
                      "serviceParamPath": "java.lang.Integer",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"打印模式枚举值（1-\\\"只打印唛头\\\", 2-\\\"打印全部信息\\\"），当前仅100_100支持选择打印模式，默认只打印唛头\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4165713,
                  "apiId": "303438",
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
                  "serviceParamPath": "com.alibaba.ascp.ae.erp.dto.selfdelivery.ErpSelfDeliveryPrintDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"略\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.ascp.po.printSelfDeliveryMarkPdf\");\nrequest.setHttpMethod(\"GET\");\nrequest.addApiParameter(\"param0\", \"{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.ascp.po.printSelfDeliveryMarkPdf','GET');\n$request->addApiParam('param0','{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.ascp.po.printSelfDeliveryMarkPdf\");\nrequest.SetHttpMethod(\"GET\");\nrequest.AddApiParameter(\"param0\", \"{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.ascp.po.printSelfDeliveryMarkPdf','GET')\nrequest.add_api_parameter(\"param0\", \"{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.ascp.po.printSelfDeliveryMarkPdf','GET')\nrequest.add_api_param('param0', '{\\\"self_delivery_no\\\":\\\"\\\\\\\"ZJ123456\\\\\\\"\\\",\\\"channel_user_id\\\":\\\"1234\\\",\\\"print_size\\\":\\\"\\\\\\\"100_100\\\\\\\"\\\",\\\"print_mode\\\":\\\"1\\\",\\\"total_box_cnt\\\":\\\"1\\\",\\\"biz_type\\\":\\\"5110000\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X GET url + 'aliexpress.ascp.po.printSelfDeliveryMarkPdf?timestamp=1782814346193&app_key=12345678&sign_method=sha256&sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC&access_token=37c66819338b4562e17675b8c5c4dbd0&param0=%7B%22self_delivery_no%22%3A%22%5C%22ZJ123456%5C%22%22%2C%22channel_user_id%22%3A%221234%22%2C%22print_size%22%3A%22%5C%22100_100%5C%22%22%2C%22print_mode%22%3A%221%22%2C%22total_box_cnt%22%3A%221%22%2C%22biz_type%22%3A%225110000%22%7D'",
                  "lang": "CURL"
                }
              ],
              "id": 1728,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_ascp_po_printSelfDeliveryMarkPdf_response\": {\n    \"result\": {\n      \"error_msg\": \"略\",\n      \"data\": \"\\\"https://1234.pdf\\\"\",\n      \"success\": \"略\",\n      \"error_code\": \"略\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"略\",\n    \"data\": \"\\\"https://1234.pdf\\\"\",\n    \"success\": \"略\",\n    \"error_code\": \"略\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1728
        },
        "endpointParams": {
          "data": [],
          "id": 1729
        },
        "lastModified": "2023-04-27 13:59:39",
        "parameters": {
          "data": [
            {
              "treeId": 4165713,
              "data": [],
              "children": [
                {
                  "treeId": 4165714,
                  "data": [],
                  "children": [],
                  "name": "self_delivery_no",
                  "id": 1729,
                  "type": "String",
                  "required": true,
                  "desc": "自送面单号,通过此接口获取：aliexpress.ascp.po.selfdelivery"
                },
                {
                  "treeId": 4165715,
                  "data": [],
                  "children": [],
                  "name": "total_box_cnt",
                  "id": 1729,
                  "type": "Number",
                  "required": false,
                  "desc": "打印箱数，[1-99]之间"
                },
                {
                  "treeId": 4165716,
                  "data": [],
                  "children": [],
                  "name": "biz_type",
                  "id": 1729,
                  "type": "Number",
                  "required": true,
                  "desc": "行业账套 aechoice全托管:5110000，AEG:288000 "
                },
                {
                  "treeId": 4165717,
                  "data": [],
                  "children": [],
                  "name": "channel_user_id",
                  "id": 1729,
                  "type": "Number",
                  "required": true,
                  "desc": "渠道seller id （可以在这个API中查询：global.seller.relation.query）， 请使用 business_type = ONE_STOP_SERVICE 的全托管店铺 channel_seller_id"
                },
                {
                  "treeId": 4165718,
                  "data": [],
                  "children": [],
                  "name": "print_size",
                  "id": 1729,
                  "type": "String",
                  "required": true,
                  "desc": "打印尺寸枚举值：\"A4\",\"100_100\""
                },
                {
                  "treeId": 4165728,
                  "data": [],
                  "children": [],
                  "name": "print_mode",
                  "id": 1729,
                  "type": "Number",
                  "required": false,
                  "desc": "打印模式枚举值（1-\"只打印唛头\", 2-\"打印全部信息\"），当前仅100_100支持选择打印模式，默认只打印唛头"
                }
              ],
              "name": "param0",
              "id": 1729,
              "type": "Object",
              "required": true,
              "desc": "略"
            }
          ],
          "id": 1729
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 4010,
        "desc": "打印自送面单",
        "outputParameters": {
          "data": [
            {
              "treeId": 4165722,
              "data": [],
              "children": [
                {
                  "treeId": 4165723,
                  "data": [],
                  "children": [],
                  "name": "data",
                  "id": 1731,
                  "type": "String",
                  "required": true,
                  "desc": "pdf地址"
                },
                {
                  "treeId": 4165724,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1731,
                  "type": "Boolean",
                  "required": true,
                  "desc": "略"
                },
                {
                  "treeId": 4165725,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1731,
                  "type": "String",
                  "required": true,
                  "desc": "略"
                },
                {
                  "treeId": 4165726,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 1731,
                  "type": "String",
                  "required": true,
                  "desc": "略"
                }
              ],
              "name": "result",
              "id": 1731,
              "type": "Object",
              "required": true,
              "desc": "略"
            }
          ],
          "id": 1731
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

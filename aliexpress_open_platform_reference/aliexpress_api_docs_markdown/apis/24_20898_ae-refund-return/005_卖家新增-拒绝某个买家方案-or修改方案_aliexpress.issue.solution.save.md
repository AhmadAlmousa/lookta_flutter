# 卖家新增(拒绝某个买家方案)or修改方案

- Category: AE-Refund&return (20898)
- Path: `aliexpress.issue.solution.save`
- Method: `GET/POST`
- Doc ID: `683`
- Latest update: 2022-04-07 16:12:58
- View count at download: 2584
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20898&path=aliexpress.issue.solution.save&methodType=GET%2FPOST

## Description

卖家新增(拒绝某个买家方案)or修改方案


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
| param_dto | Object | No | 详细参数如下 |
| &nbsp;&nbsp;&nbsp;add_seller_solution | Boolean | Yes | 是否新增方案(true新增,false修改) |
| &nbsp;&nbsp;&nbsp;add_solution_type | String | No | 方案类型(SNAD才可更改类型)：退款refund,退货退款return_and_refund |
| &nbsp;&nbsp;&nbsp;buyer_login_id | String | Yes | 买家登录id |
| &nbsp;&nbsp;&nbsp;buyer_solution_id | Number | No | 拒绝买家方案id，增加方案时必填 |
| &nbsp;&nbsp;&nbsp;issue_id | Number | Yes | 纠纷id |
| &nbsp;&nbsp;&nbsp;modify_seller_solution_id | Number | No | 修改的卖家方案id，修改方案时必填 |
| &nbsp;&nbsp;&nbsp;refund_amount | String | Yes | 新增or修改金额(元) |
| &nbsp;&nbsp;&nbsp;refund_amount_currency | String | Yes | 新增or修改金额的币种 |
| &nbsp;&nbsp;&nbsp;return_good_address_id | Number | No | 退货地址id，新增退货方案时必填 |
| &nbsp;&nbsp;&nbsp;solution_context | String | Yes | 新增or修改理由说明 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result_object | Boolean | No | 返回成功或失败结果 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 4005 | Failed to obtain the solution | Failed to retrieve the plan. Check if a plan exists. |
| 4009 | The input text needs to be non Chinese, with a length of 4-512 | The input text must not be in Chinese and must be 4 to 512 characters long. |
| 4099 | The input text needs to be non Chinese, with a length of 4-512 | The input text must not be in Chinese and must be 4 to 512 characters long. |
| 5000 | Service call failed, please try again later! | Service call failed. Please try again later! |
| 4003 | No permission to view or operate this dispute! | You have no permission to view or handle this dispute! |


## Examples

### Example 1
- complexResponseCode: {
 "aliexpress_issue_solution_save_response": {
 "result_object": "true"
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result_object": "true",
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "result_object",
      "demo": "true",
      "required": false,
      "paramType": "3",
      "mappingValue": "result->result_object",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1530049,
      "apiId": "170076",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "resultObject",
      "parentId": 1530046,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回成功或失败结果\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "2",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "param_dto",
      "demo": "",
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
          "maxSize": "",
          "paramName": "add_seller_solution",
          "demo": "false",
          "required": true,
          "paramType": "Boolean",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530035,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "addSellerSolution",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"是否新增方案(true新增,false修改)\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "add_solution_type",
          "demo": "return_and_refund",
          "required": false,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530036,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "addSolutionType",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"方案类型(SNAD才可更改类型)：退款refund,退货退款return_and_refund\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "buyer_login_id",
          "demo": "tomcs",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530037,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "buyerLoginId",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"买家登录id\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "buyer_solution_id",
          "demo": "1111",
          "required": false,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530038,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "buyerSolutionId",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"拒绝买家方案id，增加方案时必填\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "issue_id",
          "demo": "22222",
          "required": true,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530039,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "issueId",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"纠纷id\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "modify_seller_solution_id",
          "demo": "11111",
          "required": false,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530040,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "modifySellerSolutionId",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"修改的卖家方案id，修改方案时必填\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "refund_amount",
          "demo": "1.01",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530041,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "refundAmount",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"新增or修改金额(元)\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "refund_amount_currency",
          "demo": "USD",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530042,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "refundAmountCurrency",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"新增or修改金额的币种\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "return_good_address_id",
          "demo": "111111",
          "required": false,
          "paramType": "Number",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530043,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "returnGoodAddressId",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.Long",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"退货地址id，新增退货方案时必填\"}]"
        },
        {
          "serviceParamHttpType": "3",
          "serviceParamType": "1",
          "hitLog": false,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "solution_context",
          "demo": "good",
          "required": true,
          "paramType": "String",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1530045,
          "apiId": "170076",
          "docVisible": false,
          "paramOrder": "0",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "1",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "solutionContext",
          "parentId": 1530034,
          "dataSecurityLevel": "",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"新增or修改理由说明\"}]"
        }
      ],
      "maxListSize": "",
      "id": 1530034,
      "apiId": "170076",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "",
      "serviceParamPath": "com.aliexpress.issueopenapi.request.SellerAddOrModifySolutionDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"详细参数如下\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.issue.solution.save\");\nrequest.addApiParameter(\"param_dto\", \"{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.issue.solution.save');\n$request->addApiParam('param_dto','{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.issue.solution.save\");\nrequest.AddApiParameter(\"param_dto\", \"{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.issue.solution.save')\nrequest.add_api_parameter(\"param_dto\", \"{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.issue.solution.save')\nrequest.add_api_param('param_dto', '{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.issue.solution.save' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814506003' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param_dto=%7B%22add_solution_type%22%3A%22return_and_refund%22%2C%22issue_id%22%3A%2222222%22%2C%22solution_context%22%3A%22good%22%2C%22buyer_login_id%22%3A%22tomcs%22%2C%22add_seller_solution%22%3A%22false%22%2C%22refund_amount%22%3A%221.01%22%2C%22return_good_address_id%22%3A%22111111%22%2C%22refund_amount_currency%22%3A%22USD%22%2C%22modify_seller_solution_id%22%3A%2211111%22%2C%22buyer_solution_id%22%3A%221111%22%7D' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 707,
  "complexResponseCode": "{\n  \"aliexpress_issue_solution_save_response\": {\n    \"result_object\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result_object\": \"true\",\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 683,
    "lastModified": "2022-04-07 16:12:58",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2584,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 683,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Failed to obtain the solution",
              "code": "4005",
              "data": [],
              "solution": "Failed to retrieve the plan. Check if a plan exists.",
              "id": 709
            },
            {
              "codeDesc": "The input text needs to be non Chinese, with a length of 4-512",
              "code": "4009",
              "data": [],
              "solution": "The input text must not be in Chinese and must be 4 to 512 characters long.",
              "id": 709
            },
            {
              "codeDesc": "The input text needs to be non Chinese, with a length of 4-512",
              "code": "4099",
              "data": [],
              "solution": "The input text must not be in Chinese and must be 4 to 512 characters long.",
              "id": 709
            },
            {
              "codeDesc": "Service call failed, please try again later!",
              "code": "5000",
              "data": [],
              "solution": "Service call failed. Please try again later!",
              "id": 709
            },
            {
              "codeDesc": "No permission to view or operate this dispute!",
              "code": "4003",
              "data": [],
              "solution": "You have no permission to view or handle this dispute!",
              "id": 709
            }
          ],
          "id": 709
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
          "id": 708
        },
        "title": "卖家新增(拒绝某个买家方案)or修改方案",
        "path": "aliexpress.issue.solution.save",
        "examples": {
          "data": [
            {
              "output": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "result_object",
                  "demo": "true",
                  "required": false,
                  "paramType": "3",
                  "mappingValue": "result->result_object",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1530049,
                  "apiId": "170076",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "resultObject",
                  "parentId": 1530046,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回成功或失败结果\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "2",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "param_dto",
                  "demo": "",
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
                      "maxSize": "",
                      "paramName": "add_seller_solution",
                      "demo": "false",
                      "required": true,
                      "paramType": "Boolean",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530035,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "addSellerSolution",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"是否新增方案(true新增,false修改)\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "add_solution_type",
                      "demo": "return_and_refund",
                      "required": false,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530036,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "addSolutionType",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"方案类型(SNAD才可更改类型)：退款refund,退货退款return_and_refund\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "buyer_login_id",
                      "demo": "tomcs",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530037,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "buyerLoginId",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"买家登录id\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "buyer_solution_id",
                      "demo": "1111",
                      "required": false,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530038,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "buyerSolutionId",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"拒绝买家方案id，增加方案时必填\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "issue_id",
                      "demo": "22222",
                      "required": true,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530039,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "issueId",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"纠纷id\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "modify_seller_solution_id",
                      "demo": "11111",
                      "required": false,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530040,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "modifySellerSolutionId",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"修改的卖家方案id，修改方案时必填\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "refund_amount",
                      "demo": "1.01",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530041,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "refundAmount",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"新增or修改金额(元)\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "refund_amount_currency",
                      "demo": "USD",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530042,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "refundAmountCurrency",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"新增or修改金额的币种\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "return_good_address_id",
                      "demo": "111111",
                      "required": false,
                      "paramType": "Number",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530043,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "returnGoodAddressId",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.Long",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"退货地址id，新增退货方案时必填\"}]"
                    },
                    {
                      "serviceParamHttpType": "3",
                      "serviceParamType": "1",
                      "hitLog": false,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "solution_context",
                      "demo": "good",
                      "required": true,
                      "paramType": "String",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1530045,
                      "apiId": "170076",
                      "docVisible": false,
                      "paramOrder": "0",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "1",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "solutionContext",
                      "parentId": 1530034,
                      "dataSecurityLevel": "",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"新增or修改理由说明\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 1530034,
                  "apiId": "170076",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "com.aliexpress.issueopenapi.request.SellerAddOrModifySolutionDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"详细参数如下\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.issue.solution.save\");\nrequest.addApiParameter(\"param_dto\", \"{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.issue.solution.save');\n$request->addApiParam('param_dto','{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.issue.solution.save\");\nrequest.AddApiParameter(\"param_dto\", \"{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.issue.solution.save')\nrequest.add_api_parameter(\"param_dto\", \"{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.issue.solution.save')\nrequest.add_api_param('param_dto', '{\\\"add_solution_type\\\":\\\"return_and_refund\\\",\\\"issue_id\\\":\\\"22222\\\",\\\"solution_context\\\":\\\"good\\\",\\\"buyer_login_id\\\":\\\"tomcs\\\",\\\"add_seller_solution\\\":\\\"false\\\",\\\"refund_amount\\\":\\\"1.01\\\",\\\"return_good_address_id\\\":\\\"111111\\\",\\\"refund_amount_currency\\\":\\\"USD\\\",\\\"modify_seller_solution_id\\\":\\\"11111\\\",\\\"buyer_solution_id\\\":\\\"1111\\\"}')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.issue.solution.save' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814506003' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'param_dto=%7B%22add_solution_type%22%3A%22return_and_refund%22%2C%22issue_id%22%3A%2222222%22%2C%22solution_context%22%3A%22good%22%2C%22buyer_login_id%22%3A%22tomcs%22%2C%22add_seller_solution%22%3A%22false%22%2C%22refund_amount%22%3A%221.01%22%2C%22return_good_address_id%22%3A%22111111%22%2C%22refund_amount_currency%22%3A%22USD%22%2C%22modify_seller_solution_id%22%3A%2211111%22%2C%22buyer_solution_id%22%3A%221111%22%7D' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 707,
              "complexResponseCode": "{\n  \"aliexpress_issue_solution_save_response\": {\n    \"result_object\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result_object\": \"true\",\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 707
        },
        "endpointParams": {
          "data": [],
          "id": 708
        },
        "lastModified": "2022-04-07 16:12:58",
        "parameters": {
          "data": [
            {
              "treeId": 1530034,
              "data": [],
              "children": [
                {
                  "treeId": 1530035,
                  "data": [],
                  "children": [],
                  "name": "add_seller_solution",
                  "id": 708,
                  "type": "Boolean",
                  "required": true,
                  "desc": "是否新增方案(true新增,false修改)"
                },
                {
                  "treeId": 1530036,
                  "data": [],
                  "children": [],
                  "name": "add_solution_type",
                  "id": 708,
                  "type": "String",
                  "required": false,
                  "desc": "方案类型(SNAD才可更改类型)：退款refund,退货退款return_and_refund"
                },
                {
                  "treeId": 1530037,
                  "data": [],
                  "children": [],
                  "name": "buyer_login_id",
                  "id": 708,
                  "type": "String",
                  "required": true,
                  "desc": "买家登录id"
                },
                {
                  "treeId": 1530038,
                  "data": [],
                  "children": [],
                  "name": "buyer_solution_id",
                  "id": 708,
                  "type": "Number",
                  "required": false,
                  "desc": "拒绝买家方案id，增加方案时必填"
                },
                {
                  "treeId": 1530039,
                  "data": [],
                  "children": [],
                  "name": "issue_id",
                  "id": 708,
                  "type": "Number",
                  "required": true,
                  "desc": "纠纷id"
                },
                {
                  "treeId": 1530040,
                  "data": [],
                  "children": [],
                  "name": "modify_seller_solution_id",
                  "id": 708,
                  "type": "Number",
                  "required": false,
                  "desc": "修改的卖家方案id，修改方案时必填"
                },
                {
                  "treeId": 1530041,
                  "data": [],
                  "children": [],
                  "name": "refund_amount",
                  "id": 708,
                  "type": "String",
                  "required": true,
                  "desc": "新增or修改金额(元)"
                },
                {
                  "treeId": 1530042,
                  "data": [],
                  "children": [],
                  "name": "refund_amount_currency",
                  "id": 708,
                  "type": "String",
                  "required": true,
                  "desc": "新增or修改金额的币种"
                },
                {
                  "treeId": 1530043,
                  "data": [],
                  "children": [],
                  "name": "return_good_address_id",
                  "id": 708,
                  "type": "Number",
                  "required": false,
                  "desc": "退货地址id，新增退货方案时必填"
                },
                {
                  "treeId": 1530045,
                  "data": [],
                  "children": [],
                  "name": "solution_context",
                  "id": 708,
                  "type": "String",
                  "required": true,
                  "desc": "新增or修改理由说明"
                }
              ],
              "name": "param_dto",
              "id": 708,
              "type": "Object",
              "required": false,
              "desc": "详细参数如下"
            }
          ],
          "id": 708
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2584,
        "desc": "卖家新增(拒绝某个买家方案)or修改方案",
        "outputParameters": {
          "data": [
            {
              "treeId": 1530049,
              "data": [],
              "children": [],
              "name": "result_object",
              "id": 710,
              "type": "Boolean",
              "required": false,
              "desc": "返回成功或失败结果"
            }
          ],
          "id": 710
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

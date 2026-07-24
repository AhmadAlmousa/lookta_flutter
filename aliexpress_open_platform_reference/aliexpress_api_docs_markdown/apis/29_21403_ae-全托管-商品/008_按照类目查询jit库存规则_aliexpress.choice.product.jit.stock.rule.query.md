# 按照类目查询JIT库存规则

- Category: AE-全托管-商品 (21403)
- Path: `aliexpress.choice.product.jit.stock.rule.query`
- Method: `GET/POST`
- Doc ID: `1318`
- Latest update: 2023-07-05 11:12:52
- View count at download: 1861
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21403&path=aliexpress.choice.product.jit.stock.rule.query&methodType=GET%2FPOST

## Description

按照类目id查询JIT库存规则，比如JIT库存阈值等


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
| category_id | Number | Yes | 类目id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | Yes | result |
| &nbsp;&nbsp;&nbsp;success | Boolean | Yes | 接口调用结果 |
| &nbsp;&nbsp;&nbsp;product_jit_rule_dto | Object | Yes | JIT库存规则 |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;safety_threshold | Number | Yes | JIT最小安全库存阈值 |
| &nbsp;&nbsp;&nbsp;error_message | String | Yes | 错误信息 |
| &nbsp;&nbsp;&nbsp;error_code | String | Yes | 错误代码 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "aliexpress_choice_product_jit_stock_rule_query_response": {
 "result": {
 "error_message": "系统异常！",
 "success": "true",
 "error_code": "16009999",
 "product_jit_rule_dto": {
 "safety_threshold": "10"
 }
 }
 }
}
- title: default demo example
- responseCode: {
 "result": {
 "error_message": "系统异常！",
 "success": "true",
 "error_code": "16009999",
 "product_jit_rule_dto": {
 "safety_threshold": "10"
 }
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
          "id": 4045563,
          "apiId": "300952",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 4045562,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.Boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"接口调用结果\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "2",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "product_jit_rule_dto",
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
              "paramName": "safety_threshold",
              "demo": "10",
              "required": true,
              "paramType": "2",
              "mappingValue": "",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4045565,
              "apiId": "300952",
              "docVisible": true,
              "paramOrder": "",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "safetyThreshold",
              "parentId": 4045564,
              "dataSecurityLevel": "C2",
              "serviceParamPath": "java.lang.Long",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"JIT最小安全库存阈值\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4045564,
          "apiId": "300952",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "oneStopServiceProductJitRuleDTO",
          "parentId": 4045562,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "com.aliexpress.icopenapi.product.onestopservice.dto.OneStopServiceProductJitRuleDTO",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"JIT库存规则\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_message",
          "demo": "系统异常！",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4045566,
          "apiId": "300952",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMessage",
          "parentId": 4045562,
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
          "demo": "16009999",
          "required": true,
          "paramType": "1",
          "mappingValue": "",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 4045567,
          "apiId": "300952",
          "docVisible": true,
          "paramOrder": "",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 4045562,
          "dataSecurityLevel": "C2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"错误代码\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4045562,
      "apiId": "300952",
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
      "serviceParamPath": "com.aliexpress.icopenapi.product.onestopservice.dto.OneStopServiceProductJitRuleResponseDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "category_id",
      "demo": "200000367",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4045561,
      "apiId": "300952",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "categoryId",
      "parentId": 4045556,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"类目id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.choice.product.jit.stock.rule.query\");\nrequest.addApiParameter(\"category_id\", \"200000367\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.choice.product.jit.stock.rule.query');\n$request->addApiParam('category_id','200000367');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.choice.product.jit.stock.rule.query\");\nrequest.AddApiParameter(\"category_id\", \"200000367\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.choice.product.jit.stock.rule.query')\nrequest.add_api_parameter(\"category_id\", \"200000367\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.choice.product.jit.stock.rule.query')\nrequest.add_api_param('category_id', '200000367')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.choice.product.jit.stock.rule.query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814555905' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'category_id=200000367' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1816,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"aliexpress_choice_product_jit_stock_rule_query_response\": {\n    \"result\": {\n      \"error_message\": \"系统异常！\",\n      \"success\": \"true\",\n      \"error_code\": \"16009999\",\n      \"product_jit_rule_dto\": {\n        \"safety_threshold\": \"10\"\n      }\n    }\n  }\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_message\": \"系统异常！\",\n    \"success\": \"true\",\n    \"error_code\": \"16009999\",\n    \"product_jit_rule_dto\": {\n      \"safety_threshold\": \"10\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1318,
    "lastModified": "2023-07-05 11:12:52",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1861,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1318,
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
          "id": 1817
        },
        "title": "按照类目查询JIT库存规则",
        "path": "aliexpress.choice.product.jit.stock.rule.query",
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
                      "id": 4045563,
                      "apiId": "300952",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 4045562,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.Boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"接口调用结果\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "2",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "product_jit_rule_dto",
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
                          "paramName": "safety_threshold",
                          "demo": "10",
                          "required": true,
                          "paramType": "2",
                          "mappingValue": "",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4045565,
                          "apiId": "300952",
                          "docVisible": true,
                          "paramOrder": "",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "safetyThreshold",
                          "parentId": 4045564,
                          "dataSecurityLevel": "C2",
                          "serviceParamPath": "java.lang.Long",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"JIT最小安全库存阈值\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4045564,
                      "apiId": "300952",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "oneStopServiceProductJitRuleDTO",
                      "parentId": 4045562,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "com.aliexpress.icopenapi.product.onestopservice.dto.OneStopServiceProductJitRuleDTO",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"JIT库存规则\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_message",
                      "demo": "系统异常！",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4045566,
                      "apiId": "300952",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMessage",
                      "parentId": 4045562,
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
                      "demo": "16009999",
                      "required": true,
                      "paramType": "1",
                      "mappingValue": "",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 4045567,
                      "apiId": "300952",
                      "docVisible": true,
                      "paramOrder": "",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 4045562,
                      "dataSecurityLevel": "C2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"错误代码\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4045562,
                  "apiId": "300952",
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
                  "serviceParamPath": "com.aliexpress.icopenapi.product.onestopservice.dto.OneStopServiceProductJitRuleResponseDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "category_id",
                  "demo": "200000367",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4045561,
                  "apiId": "300952",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "categoryId",
                  "parentId": 4045556,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"类目id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.choice.product.jit.stock.rule.query\");\nrequest.addApiParameter(\"category_id\", \"200000367\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.choice.product.jit.stock.rule.query');\n$request->addApiParam('category_id','200000367');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.choice.product.jit.stock.rule.query\");\nrequest.AddApiParameter(\"category_id\", \"200000367\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.choice.product.jit.stock.rule.query')\nrequest.add_api_parameter(\"category_id\", \"200000367\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.choice.product.jit.stock.rule.query')\nrequest.add_api_param('category_id', '200000367')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.choice.product.jit.stock.rule.query' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814555905' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'category_id=200000367' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1816,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"aliexpress_choice_product_jit_stock_rule_query_response\": {\n    \"result\": {\n      \"error_message\": \"系统异常！\",\n      \"success\": \"true\",\n      \"error_code\": \"16009999\",\n      \"product_jit_rule_dto\": {\n        \"safety_threshold\": \"10\"\n      }\n    }\n  }\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_message\": \"系统异常！\",\n    \"success\": \"true\",\n    \"error_code\": \"16009999\",\n    \"product_jit_rule_dto\": {\n      \"safety_threshold\": \"10\"\n    }\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1816
        },
        "endpointParams": {
          "data": [],
          "id": 1817
        },
        "lastModified": "2023-07-05 11:12:52",
        "parameters": {
          "data": [
            {
              "treeId": 4045561,
              "data": [],
              "children": [],
              "name": "category_id",
              "id": 1817,
              "type": "Number",
              "required": true,
              "desc": "类目id"
            }
          ],
          "id": 1817
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1861,
        "desc": "按照类目id查询JIT库存规则，比如JIT库存阈值等",
        "outputParameters": {
          "data": [
            {
              "treeId": 4045562,
              "data": [],
              "children": [
                {
                  "treeId": 4045563,
                  "data": [],
                  "children": [],
                  "name": "success",
                  "id": 1819,
                  "type": "Boolean",
                  "required": true,
                  "desc": "接口调用结果"
                },
                {
                  "treeId": 4045564,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4045565,
                      "data": [],
                      "children": [],
                      "name": "safety_threshold",
                      "id": 1819,
                      "type": "Number",
                      "required": true,
                      "desc": "JIT最小安全库存阈值"
                    }
                  ],
                  "name": "product_jit_rule_dto",
                  "id": 1819,
                  "type": "Object",
                  "required": true,
                  "desc": "JIT库存规则"
                },
                {
                  "treeId": 4045566,
                  "data": [],
                  "children": [],
                  "name": "error_message",
                  "id": 1819,
                  "type": "String",
                  "required": true,
                  "desc": "错误信息"
                },
                {
                  "treeId": 4045567,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 1819,
                  "type": "String",
                  "required": true,
                  "desc": "错误代码"
                }
              ],
              "name": "result",
              "id": 1819,
              "type": "Object",
              "required": true,
              "desc": "result"
            }
          ],
          "id": 1819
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

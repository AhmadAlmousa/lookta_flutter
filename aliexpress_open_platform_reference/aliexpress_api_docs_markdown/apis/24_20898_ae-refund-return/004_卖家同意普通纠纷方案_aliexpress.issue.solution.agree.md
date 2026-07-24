# 卖家同意普通纠纷方案

- Category: AE-Refund&return (20898)
- Path: `aliexpress.issue.solution.agree`
- Method: `GET/POST`
- Doc ID: `682`
- Latest update: 2022-04-07 16:12:58
- View count at download: 2499
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20898&path=aliexpress.issue.solution.agree&methodType=GET%2FPOST

## Description

卖家同意普通纠纷方案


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
| buyer_login_id | String | Yes | 买家登录id |
| issue_id | Number | Yes | 纠纷id |
| return_address_id | Number | No | 若退货需提供退货地址id |
| solution_id | Number | Yes | 同意方案id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result_object | Boolean | No | 是否成功 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 4005 | Failed to obtain the solution | Failed to retrieve the plan. Check if a plan exists. |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "aliexpress_issue_solution_agree_response": {
 "result_object": "true"
 }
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
      "id": 1378665,
      "apiId": "164083",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "resultObject",
      "parentId": 1378662,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否成功\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "buyer_login_id",
      "demo": "tomdddd",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1378657,
      "apiId": "164083",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "buyerLoginId",
      "parentId": 1378656,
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
      "paramName": "issue_id",
      "demo": "124567",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1378658,
      "apiId": "164083",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "issueId",
      "parentId": 1378656,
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
      "paramName": "return_address_id",
      "demo": "456789",
      "required": false,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1378659,
      "apiId": "164083",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "returnAddressId",
      "parentId": 1378656,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"若退货需提供退货地址id\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "solution_id",
      "demo": "1234567",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1378661,
      "apiId": "164083",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "solutionId",
      "parentId": 1378656,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"同意方案id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.issue.solution.agree\");\nrequest.addApiParameter(\"buyer_login_id\", \"tomdddd\");\nrequest.addApiParameter(\"issue_id\", \"124567\");\nrequest.addApiParameter(\"return_address_id\", \"456789\");\nrequest.addApiParameter(\"solution_id\", \"1234567\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.issue.solution.agree');\n$request->addApiParam('buyer_login_id','tomdddd');\n$request->addApiParam('issue_id','124567');\n$request->addApiParam('return_address_id','456789');\n$request->addApiParam('solution_id','1234567');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.issue.solution.agree\");\nrequest.AddApiParameter(\"buyer_login_id\", \"tomdddd\");\nrequest.AddApiParameter(\"issue_id\", \"124567\");\nrequest.AddApiParameter(\"return_address_id\", \"456789\");\nrequest.AddApiParameter(\"solution_id\", \"1234567\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.issue.solution.agree')\nrequest.add_api_parameter(\"buyer_login_id\", \"tomdddd\")\nrequest.add_api_parameter(\"issue_id\", \"124567\")\nrequest.add_api_parameter(\"return_address_id\", \"456789\")\nrequest.add_api_parameter(\"solution_id\", \"1234567\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.issue.solution.agree')\nrequest.add_api_param('buyer_login_id', 'tomdddd')\nrequest.add_api_param('issue_id', '124567')\nrequest.add_api_param('return_address_id', '456789')\nrequest.add_api_param('solution_id', '1234567')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.issue.solution.agree' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814505063' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'buyer_login_id=tomdddd' \\\n-d 'issue_id=124567' \\\n-d 'return_address_id=456789' \\\n-d 'solution_id=1234567' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 520,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"aliexpress_issue_solution_agree_response\": {\n    \"result_object\": \"true\"\n  }\n}",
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
    "id": 682,
    "lastModified": "2022-04-07 16:12:58",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2499,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 682,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "Failed to obtain the solution",
              "code": "4005",
              "data": [],
              "solution": " Failed to retrieve the plan. Check if a plan exists.",
              "id": 522
            }
          ],
          "id": 522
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
          "id": 521
        },
        "title": "卖家同意普通纠纷方案",
        "path": "aliexpress.issue.solution.agree",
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
                  "id": 1378665,
                  "apiId": "164083",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "resultObject",
                  "parentId": 1378662,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否成功\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "buyer_login_id",
                  "demo": "tomdddd",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1378657,
                  "apiId": "164083",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "buyerLoginId",
                  "parentId": 1378656,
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
                  "paramName": "issue_id",
                  "demo": "124567",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1378658,
                  "apiId": "164083",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "issueId",
                  "parentId": 1378656,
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
                  "paramName": "return_address_id",
                  "demo": "456789",
                  "required": false,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1378659,
                  "apiId": "164083",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "returnAddressId",
                  "parentId": 1378656,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"若退货需提供退货地址id\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "solution_id",
                  "demo": "1234567",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1378661,
                  "apiId": "164083",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "solutionId",
                  "parentId": 1378656,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"同意方案id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.issue.solution.agree\");\nrequest.addApiParameter(\"buyer_login_id\", \"tomdddd\");\nrequest.addApiParameter(\"issue_id\", \"124567\");\nrequest.addApiParameter(\"return_address_id\", \"456789\");\nrequest.addApiParameter(\"solution_id\", \"1234567\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.issue.solution.agree');\n$request->addApiParam('buyer_login_id','tomdddd');\n$request->addApiParam('issue_id','124567');\n$request->addApiParam('return_address_id','456789');\n$request->addApiParam('solution_id','1234567');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.issue.solution.agree\");\nrequest.AddApiParameter(\"buyer_login_id\", \"tomdddd\");\nrequest.AddApiParameter(\"issue_id\", \"124567\");\nrequest.AddApiParameter(\"return_address_id\", \"456789\");\nrequest.AddApiParameter(\"solution_id\", \"1234567\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.issue.solution.agree')\nrequest.add_api_parameter(\"buyer_login_id\", \"tomdddd\")\nrequest.add_api_parameter(\"issue_id\", \"124567\")\nrequest.add_api_parameter(\"return_address_id\", \"456789\")\nrequest.add_api_parameter(\"solution_id\", \"1234567\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.issue.solution.agree')\nrequest.add_api_param('buyer_login_id', 'tomdddd')\nrequest.add_api_param('issue_id', '124567')\nrequest.add_api_param('return_address_id', '456789')\nrequest.add_api_param('solution_id', '1234567')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.issue.solution.agree' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814505063' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'buyer_login_id=tomdddd' \\\n-d 'issue_id=124567' \\\n-d 'return_address_id=456789' \\\n-d 'solution_id=1234567' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 520,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"aliexpress_issue_solution_agree_response\": {\n    \"result_object\": \"true\"\n  }\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result_object\": \"true\",\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 520
        },
        "endpointParams": {
          "data": [],
          "id": 521
        },
        "lastModified": "2022-04-07 16:12:58",
        "parameters": {
          "data": [
            {
              "treeId": 1378657,
              "data": [],
              "children": [],
              "name": "buyer_login_id",
              "id": 521,
              "type": "String",
              "required": true,
              "desc": "买家登录id"
            },
            {
              "treeId": 1378658,
              "data": [],
              "children": [],
              "name": "issue_id",
              "id": 521,
              "type": "Number",
              "required": true,
              "desc": "纠纷id"
            },
            {
              "treeId": 1378659,
              "data": [],
              "children": [],
              "name": "return_address_id",
              "id": 521,
              "type": "Number",
              "required": false,
              "desc": "若退货需提供退货地址id"
            },
            {
              "treeId": 1378661,
              "data": [],
              "children": [],
              "name": "solution_id",
              "id": 521,
              "type": "Number",
              "required": true,
              "desc": "同意方案id"
            }
          ],
          "id": 521
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2499,
        "desc": "卖家同意普通纠纷方案",
        "outputParameters": {
          "data": [
            {
              "treeId": 1378665,
              "data": [],
              "children": [],
              "name": "result_object",
              "id": 706,
              "type": "Boolean",
              "required": false,
              "desc": "是否成功"
            }
          ],
          "id": 706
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

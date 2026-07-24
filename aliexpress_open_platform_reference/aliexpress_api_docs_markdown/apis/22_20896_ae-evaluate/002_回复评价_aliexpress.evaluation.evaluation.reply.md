# 回复评价

- Category: AE-Evaluate (20896)
- Path: `aliexpress.evaluation.evaluation.reply`
- Method: `GET/POST`
- Doc ID: `478`
- Latest update: 2022-03-28 19:57:44
- View count at download: 1994
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20896&path=aliexpress.evaluation.evaluation.reply&methodType=GET%2FPOST

## Description

回复已生效的订单评价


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
| child_order_id | Number | Yes | 要回复的子订单id |
| parent_order_id | Number | Yes | 父订单id |
| text | String | Yes | 回复内容 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| target | Boolean | No | 操作是否成功 |
| time_stamp | String | No | timeStamp |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_evaluation_evaluation_reply_response": {
 "target": "true"
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "request_id": "0ba2887315178178017221014",
 "target": "true"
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
      "paramName": "target",
      "demo": "true",
      "required": false,
      "paramType": "3",
      "mappingValue": "result->target",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1343222,
      "apiId": "162840",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "target",
      "parentId": 1343218,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"操作是否成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": null,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "time_stamp",
      "demo": "",
      "required": false,
      "paramType": "1",
      "mappingValue": "result->time_stamp",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1343223,
      "apiId": "162840",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "timeStamp",
      "parentId": 1343218,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.util.Date",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"timeStamp\"}]"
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
      "paramName": "child_order_id",
      "demo": "112234456",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1343215,
      "apiId": "162840",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "childOrderId",
      "parentId": 1343214,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"要回复的子订单id\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "parent_order_id",
      "demo": "112234567",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1343216,
      "apiId": "162840",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "parentOrderId",
      "parentId": 1343214,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"父订单id\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "text",
      "demo": "good",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1343217,
      "apiId": "162840",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "text",
      "parentId": 1343214,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"回复内容\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.evaluation.evaluation.reply\");\nrequest.addApiParameter(\"child_order_id\", \"112234456\");\nrequest.addApiParameter(\"parent_order_id\", \"112234567\");\nrequest.addApiParameter(\"text\", \"good\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.evaluation.evaluation.reply');\n$request->addApiParam('child_order_id','112234456');\n$request->addApiParam('parent_order_id','112234567');\n$request->addApiParam('text','good');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.evaluation.evaluation.reply\");\nrequest.AddApiParameter(\"child_order_id\", \"112234456\");\nrequest.AddApiParameter(\"parent_order_id\", \"112234567\");\nrequest.AddApiParameter(\"text\", \"good\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.evaluation.evaluation.reply')\nrequest.add_api_parameter(\"child_order_id\", \"112234456\")\nrequest.add_api_parameter(\"parent_order_id\", \"112234567\")\nrequest.add_api_parameter(\"text\", \"good\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.evaluation.evaluation.reply')\nrequest.add_api_param('child_order_id', '112234456')\nrequest.add_api_param('parent_order_id', '112234567')\nrequest.add_api_param('text', 'good')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.evaluation.evaluation.reply' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814486446' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'child_order_id=112234456' \\\n-d 'parent_order_id=112234567' \\\n-d 'text=good' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 10,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_evaluation_evaluation_reply_response\": {\n    \"target\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"target\": \"true\"\n}"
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
    "id": 478,
    "lastModified": "2022-03-28 19:57:44",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1994,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 478,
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
          "id": 11
        },
        "title": "回复评价",
        "path": "aliexpress.evaluation.evaluation.reply",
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
                  "paramName": "target",
                  "demo": "true",
                  "required": false,
                  "paramType": "3",
                  "mappingValue": "result->target",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1343222,
                  "apiId": "162840",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "target",
                  "parentId": 1343218,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"操作是否成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "time_stamp",
                  "demo": "",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->time_stamp",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1343223,
                  "apiId": "162840",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "timeStamp",
                  "parentId": 1343218,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.util.Date",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"timeStamp\"}]"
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
                  "paramName": "child_order_id",
                  "demo": "112234456",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1343215,
                  "apiId": "162840",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "childOrderId",
                  "parentId": 1343214,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"要回复的子订单id\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "parent_order_id",
                  "demo": "112234567",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1343216,
                  "apiId": "162840",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "parentOrderId",
                  "parentId": 1343214,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"父订单id\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "text",
                  "demo": "good",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1343217,
                  "apiId": "162840",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "text",
                  "parentId": 1343214,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"回复内容\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.evaluation.evaluation.reply\");\nrequest.addApiParameter(\"child_order_id\", \"112234456\");\nrequest.addApiParameter(\"parent_order_id\", \"112234567\");\nrequest.addApiParameter(\"text\", \"good\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.evaluation.evaluation.reply');\n$request->addApiParam('child_order_id','112234456');\n$request->addApiParam('parent_order_id','112234567');\n$request->addApiParam('text','good');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.evaluation.evaluation.reply\");\nrequest.AddApiParameter(\"child_order_id\", \"112234456\");\nrequest.AddApiParameter(\"parent_order_id\", \"112234567\");\nrequest.AddApiParameter(\"text\", \"good\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.evaluation.evaluation.reply')\nrequest.add_api_parameter(\"child_order_id\", \"112234456\")\nrequest.add_api_parameter(\"parent_order_id\", \"112234567\")\nrequest.add_api_parameter(\"text\", \"good\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.evaluation.evaluation.reply')\nrequest.add_api_param('child_order_id', '112234456')\nrequest.add_api_param('parent_order_id', '112234567')\nrequest.add_api_param('text', 'good')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.evaluation.evaluation.reply' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814486446' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'child_order_id=112234456' \\\n-d 'parent_order_id=112234567' \\\n-d 'text=good' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 10,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_evaluation_evaluation_reply_response\": {\n    \"target\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\",\n  \"target\": \"true\"\n}"
            }
          ],
          "id": 10
        },
        "endpointParams": {
          "data": [],
          "id": 11
        },
        "lastModified": "2022-03-28 19:57:44",
        "parameters": {
          "data": [
            {
              "treeId": 1343215,
              "data": [],
              "children": [],
              "name": "child_order_id",
              "id": 11,
              "type": "Number",
              "required": true,
              "desc": "要回复的子订单id"
            },
            {
              "treeId": 1343216,
              "data": [],
              "children": [],
              "name": "parent_order_id",
              "id": 11,
              "type": "Number",
              "required": true,
              "desc": "父订单id"
            },
            {
              "treeId": 1343217,
              "data": [],
              "children": [],
              "name": "text",
              "id": 11,
              "type": "String",
              "required": true,
              "desc": "回复内容"
            }
          ],
          "id": 11
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1994,
        "desc": "回复已生效的订单评价",
        "outputParameters": {
          "data": [
            {
              "treeId": 1343222,
              "data": [],
              "children": [],
              "name": "target",
              "id": 683,
              "type": "Boolean",
              "required": false,
              "desc": "操作是否成功"
            },
            {
              "treeId": 1343223,
              "data": [],
              "children": [],
              "name": "time_stamp",
              "id": 683,
              "type": "String",
              "required": false,
              "desc": "timeStamp"
            }
          ],
          "id": 683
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

# syncDeposit

- Category: AE-Financial-Risk-Control (21412)
- Path: `/risk/syncDeposit`
- Method: `GET/POST`
- Doc ID: `1295`
- Latest update: 2023-05-31 11:16:13
- View count at download: 999
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=21412&path=%2Frisk%2FsyncDeposit&methodType=GET%2FPOST

## Description

提前放款保证金同步接口


## Endpoint Parameters

_None documented._


## Common Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| app_key | String | Yes | Unique app ID issued by AE Open Platform console when you apply for an app category |
| timestamp | String | Yes | The time stamp of the request e.g. 2022-04-28 10:46:37 (TOP Protocol) or 1651113997000 (GOP Protocol), with less than 7200s difference from UTC time |
| access_token | String | No | API interface call credentials |
| sign_method | String | Yes | The HMAC hash algorithm you are using to calculate your signature |
| sign | String | Yes | Part of the authentication process that is used for identifying and verifying who is sending a request (click here (https://developers.aliexpress.com/doc.htm?docId=107468&docType=1) for details) |


## Request Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| sellerLoginId | String | Yes | 商家登陆ID |
| sellerAliId | Number | Yes | 商家数字ID |
| fixedDepositAmt | Number | Yes | 保证金额 |
| fixedDepositCcy | String | Yes | 保证金币种 |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| success | Boolean | No | 是否成功 |
| errorCode | String | No | 错误码 |
| errorMessage | String | No | 错误信息 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "/risk/syncDeposit_response": {
 "success": "true",
 "errorMessage": "sellerAliId is null.",
 "errorCode": "NullPointerException"
 },
 "code": "0",
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "code": "0",
 "success": "true",
 "errorMessage": "sellerAliId is null.",
 "errorCode": "NullPointerException",
 "request_id": "0ba2887315178178017221014"
}
```json
{
  "output": [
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
      "paramType": "3",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050117,
      "apiId": "301150",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "success",
      "parentId": 4050116,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"是否成功\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "errorCode",
      "demo": "NullPointerException",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050118,
      "apiId": "301150",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorCode",
      "parentId": 4050116,
      "dataSecurityLevel": "C2",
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
      "paramName": "errorMessage",
      "demo": "sellerAliId is null.",
      "required": false,
      "paramType": "1",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050119,
      "apiId": "301150",
      "docVisible": false,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "errorMessage",
      "parentId": 4050116,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"错误信息\"}]"
    }
  ],
  "input": [
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "sellerLoginId",
      "demo": "cn12345",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050112,
      "apiId": "301150",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "sellerLoginId",
      "parentId": 4050111,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"商家登陆ID\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "sellerAliId",
      "demo": "2123456",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050113,
      "apiId": "301150",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "sellerAliId",
      "parentId": 4050111,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"商家数字ID\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "fixedDepositAmt",
      "demo": "12300",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050114,
      "apiId": "301150",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "fixedDepositAmt",
      "parentId": 4050111,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"保证金额\"}]"
    },
    {
      "serviceParamHttpType": "",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "fixedDepositCcy",
      "demo": "CNY",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4050115,
      "apiId": "301150",
      "docVisible": true,
      "paramOrder": "",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "fixedDepositCcy",
      "parentId": 4050111,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"保证金币种\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/risk/syncDeposit\");\nrequest.addApiParameter(\"sellerLoginId\", \"cn12345\");\nrequest.addApiParameter(\"sellerAliId\", \"2123456\");\nrequest.addApiParameter(\"fixedDepositAmt\", \"12300\");\nrequest.addApiParameter(\"fixedDepositCcy\", \"CNY\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/risk/syncDeposit');\n$request->addApiParam('sellerLoginId','cn12345');\n$request->addApiParam('sellerAliId','2123456');\n$request->addApiParam('fixedDepositAmt','12300');\n$request->addApiParam('fixedDepositCcy','CNY');\nvar_dump($c->execute($request));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/risk/syncDeposit\");\nrequest.AddApiParameter(\"sellerLoginId\", \"cn12345\");\nrequest.AddApiParameter(\"sellerAliId\", \"2123456\");\nrequest.AddApiParameter(\"fixedDepositAmt\", \"12300\");\nrequest.AddApiParameter(\"fixedDepositCcy\", \"CNY\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/risk/syncDeposit')\nrequest.add_api_parameter(\"sellerLoginId\", \"cn12345\")\nrequest.add_api_parameter(\"sellerAliId\", \"2123456\")\nrequest.add_api_parameter(\"fixedDepositAmt\", \"12300\")\nrequest.add_api_parameter(\"fixedDepositCcy\", \"CNY\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/risk/syncDeposit')\nrequest.add_api_param('sellerLoginId', 'cn12345')\nrequest.add_api_param('sellerAliId', '2123456')\nrequest.add_api_param('fixedDepositAmt', '12300')\nrequest.add_api_param('fixedDepositCcy', 'CNY')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + '/risk/syncDeposit' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814083547' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'sellerLoginId=cn12345' \\\n-d 'sellerAliId=2123456' \\\n-d 'fixedDepositAmt=12300' \\\n-d 'fixedDepositCcy=CNY' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 1764,
  "complexResponseCode": "{\n  \"/risk/syncDeposit_response\": {\n    \"success\": \"true\",\n    \"errorMessage\": \"sellerAliId is null.\",\n    \"errorCode\": \"NullPointerException\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"code\": \"0\",\n  \"success\": \"true\",\n  \"errorMessage\": \"sellerAliId is null.\",\n  \"errorCode\": \"NullPointerException\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 1295,
    "lastModified": "2023-05-31 11:16:13",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 999,
    "authType": 0,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 1295,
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
              "required": false,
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
          "id": 1765
        },
        "title": "syncDeposit",
        "path": "/risk/syncDeposit",
        "examples": {
          "data": [
            {
              "output": [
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
                  "paramType": "3",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050117,
                  "apiId": "301150",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "success",
                  "parentId": 4050116,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"是否成功\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "errorCode",
                  "demo": "NullPointerException",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050118,
                  "apiId": "301150",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorCode",
                  "parentId": 4050116,
                  "dataSecurityLevel": "C2",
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
                  "paramName": "errorMessage",
                  "demo": "sellerAliId is null.",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050119,
                  "apiId": "301150",
                  "docVisible": false,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "errorMessage",
                  "parentId": 4050116,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"错误信息\"}]"
                }
              ],
              "input": [
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "sellerLoginId",
                  "demo": "cn12345",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050112,
                  "apiId": "301150",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "sellerLoginId",
                  "parentId": 4050111,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"商家登陆ID\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "sellerAliId",
                  "demo": "2123456",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050113,
                  "apiId": "301150",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "sellerAliId",
                  "parentId": 4050111,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"商家数字ID\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "fixedDepositAmt",
                  "demo": "12300",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050114,
                  "apiId": "301150",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "fixedDepositAmt",
                  "parentId": 4050111,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"保证金额\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "fixedDepositCcy",
                  "demo": "CNY",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050115,
                  "apiId": "301150",
                  "docVisible": true,
                  "paramOrder": "",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "fixedDepositCcy",
                  "parentId": 4050111,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"保证金币种\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"/risk/syncDeposit\");\nrequest.addApiParameter(\"sellerLoginId\", \"cn12345\");\nrequest.addApiParameter(\"sellerAliId\", \"2123456\");\nrequest.addApiParameter(\"fixedDepositAmt\", \"12300\");\nrequest.addApiParameter(\"fixedDepositCcy\", \"CNY\");\nIopResponse response = client.execute(request, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('/risk/syncDeposit');\n$request->addApiParam('sellerLoginId','cn12345');\n$request->addApiParam('sellerAliId','2123456');\n$request->addApiParam('fixedDepositAmt','12300');\n$request->addApiParam('fixedDepositCcy','CNY');\nvar_dump($c->execute($request));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"/risk/syncDeposit\");\nrequest.AddApiParameter(\"sellerLoginId\", \"cn12345\");\nrequest.AddApiParameter(\"sellerAliId\", \"2123456\");\nrequest.AddApiParameter(\"fixedDepositAmt\", \"12300\");\nrequest.AddApiParameter(\"fixedDepositCcy\", \"CNY\");\nIopResponse response = client.Execute(request);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('/risk/syncDeposit')\nrequest.add_api_parameter(\"sellerLoginId\", \"cn12345\")\nrequest.add_api_parameter(\"sellerAliId\", \"2123456\")\nrequest.add_api_parameter(\"fixedDepositAmt\", \"12300\")\nrequest.add_api_parameter(\"fixedDepositCcy\", \"CNY\")\nresponse = client.execute(request)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('/risk/syncDeposit')\nrequest.add_api_param('sellerLoginId', 'cn12345')\nrequest.add_api_param('sellerAliId', '2123456')\nrequest.add_api_param('fixedDepositAmt', '12300')\nrequest.add_api_param('fixedDepositCcy', 'CNY')\nresponse = client.execute(request)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + '/risk/syncDeposit' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814083547' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'sellerLoginId=cn12345' \\\n-d 'sellerAliId=2123456' \\\n-d 'fixedDepositAmt=12300' \\\n-d 'fixedDepositCcy=CNY' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 1764,
              "complexResponseCode": "{\n  \"/risk/syncDeposit_response\": {\n    \"success\": \"true\",\n    \"errorMessage\": \"sellerAliId is null.\",\n    \"errorCode\": \"NullPointerException\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"code\": \"0\",\n  \"success\": \"true\",\n  \"errorMessage\": \"sellerAliId is null.\",\n  \"errorCode\": \"NullPointerException\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 1764
        },
        "endpointParams": {
          "data": [],
          "id": 1765
        },
        "lastModified": "2023-05-31 11:16:13",
        "parameters": {
          "data": [
            {
              "treeId": 4050112,
              "data": [],
              "children": [],
              "name": "sellerLoginId",
              "id": 1765,
              "type": "String",
              "required": true,
              "desc": "商家登陆ID"
            },
            {
              "treeId": 4050113,
              "data": [],
              "children": [],
              "name": "sellerAliId",
              "id": 1765,
              "type": "Number",
              "required": true,
              "desc": "商家数字ID"
            },
            {
              "treeId": 4050114,
              "data": [],
              "children": [],
              "name": "fixedDepositAmt",
              "id": 1765,
              "type": "Number",
              "required": true,
              "desc": "保证金额"
            },
            {
              "treeId": 4050115,
              "data": [],
              "children": [],
              "name": "fixedDepositCcy",
              "id": 1765,
              "type": "String",
              "required": true,
              "desc": "保证金币种"
            }
          ],
          "id": 1765
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 999,
        "desc": "提前放款保证金同步接口",
        "outputParameters": {
          "data": [
            {
              "treeId": 4050117,
              "data": [],
              "children": [],
              "name": "success",
              "id": 1767,
              "type": "Boolean",
              "required": false,
              "desc": "是否成功"
            },
            {
              "treeId": 4050118,
              "data": [],
              "children": [],
              "name": "errorCode",
              "id": 1767,
              "type": "String",
              "required": false,
              "desc": "错误码"
            },
            {
              "treeId": 4050119,
              "data": [],
              "children": [],
              "name": "errorMessage",
              "id": 1767,
              "type": "String",
              "required": false,
              "desc": "错误信息"
            }
          ],
          "id": 1767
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

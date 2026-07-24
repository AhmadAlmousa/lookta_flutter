# 查询会员账户等级

- Category: AE-Member (20915)
- Path: `aliexpress.member.redefining.queryaccountlevel`
- Method: `GET/POST`
- Doc ID: `699`
- Latest update: 2022-04-07 16:14:06
- View count at download: 1248
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20915&path=aliexpress.member.redefining.queryaccountlevel&methodType=GET%2FPOST

## Description

根据买家登录ID查询会员等级。平台对买家层级的标识，以A0-A4五个等级进行标注，数字越高，等级越高，买家越活跃，购买力越强,卖家朋友可根据买家分层更好的服务于买家。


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
| login_id | String | Yes | 买家账号ID |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | 会员等级情况 |
| &nbsp;&nbsp;&nbsp;level | String | No | 会员等级 |
| &nbsp;&nbsp;&nbsp;error_code | String | No | 错误码 |
| &nbsp;&nbsp;&nbsp;error_msg | String | No | 错误信息 |
| &nbsp;&nbsp;&nbsp;is_success | Boolean | No | 查询是否成功 |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_member_redefining_queryaccountlevel_response": {
 "result": {
 "error_msg": "权限不足，不能访问",
 "level": "A0",
 "error_code": "10001",
 "is_success": "true"
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "error_msg": "权限不足，不能访问",
 "level": "A0",
 "error_code": "10001",
 "is_success": "true"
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
      "demo": "详细参考如下",
      "required": false,
      "paramType": "4",
      "mappingValue": "result",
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
          "paramName": "level",
          "demo": "A0",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->level",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1167634,
          "apiId": "156501",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "level",
          "parentId": 1167633,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.lang.String",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"会员等级\"}]"
        },
        {
          "serviceParamHttpType": "",
          "serviceParamType": "1",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "error_code",
          "demo": "10001",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->error_code",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1167635,
          "apiId": "156501",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorCode",
          "parentId": 1167633,
          "dataSecurityLevel": "s2",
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
          "demo": "权限不足，不能访问",
          "required": false,
          "paramType": "1",
          "mappingValue": "result->error_msg",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1167636,
          "apiId": "156501",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "errorMsg",
          "parentId": 1167633,
          "dataSecurityLevel": "s2",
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
          "paramName": "is_success",
          "demo": "true",
          "required": false,
          "paramType": "3",
          "mappingValue": "result->is_success",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [],
          "maxListSize": "",
          "id": 1167637,
          "apiId": "156501",
          "docVisible": null,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "success",
          "parentId": 1167633,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "boolean",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"查询是否成功\"}]"
        }
      ],
      "maxListSize": "",
      "id": 1167633,
      "apiId": "156501",
      "docVisible": null,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.bahave.AccountResultDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"会员等级情况\"}]"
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
      "paramName": "login_id",
      "demo": "jordenmail",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 1167632,
      "apiId": "156501",
      "docVisible": false,
      "paramOrder": "1",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"买家账号ID\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.member.redefining.queryaccountlevel\");\nrequest.addApiParameter(\"login_id\", \"jordenmail\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.member.redefining.queryaccountlevel');\n$request->addApiParam('login_id','jordenmail');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.member.redefining.queryaccountlevel\");\nrequest.AddApiParameter(\"login_id\", \"jordenmail\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.member.redefining.queryaccountlevel')\nrequest.add_api_parameter(\"login_id\", \"jordenmail\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.member.redefining.queryaccountlevel')\nrequest.add_api_param('login_id', 'jordenmail')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.member.redefining.queryaccountlevel' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814531701' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'login_id=jordenmail' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 490,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_member_redefining_queryaccountlevel_response\": {\n    \"result\": {\n      \"error_msg\": \"权限不足，不能访问\",\n      \"level\": \"A0\",\n      \"error_code\": \"10001\",\n      \"is_success\": \"true\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"权限不足，不能访问\",\n    \"level\": \"A0\",\n    \"error_code\": \"10001\",\n    \"is_success\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 699,
    "lastModified": "2022-04-07 16:14:06",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 1248,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 699,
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
          "id": 491
        },
        "title": "查询会员账户等级",
        "path": "aliexpress.member.redefining.queryaccountlevel",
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
                  "demo": "详细参考如下",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "result",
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
                      "paramName": "level",
                      "demo": "A0",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->level",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1167634,
                      "apiId": "156501",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "level",
                      "parentId": 1167633,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.lang.String",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"会员等级\"}]"
                    },
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "1",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "error_code",
                      "demo": "10001",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->error_code",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1167635,
                      "apiId": "156501",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorCode",
                      "parentId": 1167633,
                      "dataSecurityLevel": "s2",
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
                      "demo": "权限不足，不能访问",
                      "required": false,
                      "paramType": "1",
                      "mappingValue": "result->error_msg",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1167636,
                      "apiId": "156501",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "errorMsg",
                      "parentId": 1167633,
                      "dataSecurityLevel": "s2",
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
                      "paramName": "is_success",
                      "demo": "true",
                      "required": false,
                      "paramType": "3",
                      "mappingValue": "result->is_success",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [],
                      "maxListSize": "",
                      "id": 1167637,
                      "apiId": "156501",
                      "docVisible": null,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "success",
                      "parentId": 1167633,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "boolean",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"查询是否成功\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 1167633,
                  "apiId": "156501",
                  "docVisible": null,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "com.alibaba.intl.ae.biz.aeop.share.dataobject.bahave.AccountResultDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"会员等级情况\"}]"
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
                  "paramName": "login_id",
                  "demo": "jordenmail",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 1167632,
                  "apiId": "156501",
                  "docVisible": false,
                  "paramOrder": "1",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"买家账号ID\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.member.redefining.queryaccountlevel\");\nrequest.addApiParameter(\"login_id\", \"jordenmail\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.member.redefining.queryaccountlevel');\n$request->addApiParam('login_id','jordenmail');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.member.redefining.queryaccountlevel\");\nrequest.AddApiParameter(\"login_id\", \"jordenmail\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.member.redefining.queryaccountlevel')\nrequest.add_api_parameter(\"login_id\", \"jordenmail\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.member.redefining.queryaccountlevel')\nrequest.add_api_param('login_id', 'jordenmail')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.member.redefining.queryaccountlevel' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814531701' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'login_id=jordenmail' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 490,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_member_redefining_queryaccountlevel_response\": {\n    \"result\": {\n      \"error_msg\": \"权限不足，不能访问\",\n      \"level\": \"A0\",\n      \"error_code\": \"10001\",\n      \"is_success\": \"true\"\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"error_msg\": \"权限不足，不能访问\",\n    \"level\": \"A0\",\n    \"error_code\": \"10001\",\n    \"is_success\": \"true\"\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 490
        },
        "endpointParams": {
          "data": [],
          "id": 491
        },
        "lastModified": "2022-04-07 16:14:06",
        "parameters": {
          "data": [
            {
              "treeId": 1167632,
              "data": [],
              "children": [],
              "name": "login_id",
              "id": 491,
              "type": "String",
              "required": true,
              "desc": "买家账号ID"
            }
          ],
          "id": 491
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 1248,
        "desc": "根据买家登录ID查询会员等级。平台对买家层级的标识，以A0-A4五个等级进行标注，数字越高，等级越高，买家越活跃，购买力越强,卖家朋友可根据买家分层更好的服务于买家。",
        "outputParameters": {
          "data": [
            {
              "treeId": 1167633,
              "data": [],
              "children": [
                {
                  "treeId": 1167634,
                  "data": [],
                  "children": [],
                  "name": "level",
                  "id": 607,
                  "type": "String",
                  "required": false,
                  "desc": "会员等级"
                },
                {
                  "treeId": 1167635,
                  "data": [],
                  "children": [],
                  "name": "error_code",
                  "id": 607,
                  "type": "String",
                  "required": false,
                  "desc": "错误码"
                },
                {
                  "treeId": 1167636,
                  "data": [],
                  "children": [],
                  "name": "error_msg",
                  "id": 607,
                  "type": "String",
                  "required": false,
                  "desc": "错误信息"
                },
                {
                  "treeId": 1167637,
                  "data": [],
                  "children": [],
                  "name": "is_success",
                  "id": 607,
                  "type": "Boolean",
                  "required": false,
                  "desc": "查询是否成功"
                }
              ],
              "name": "result",
              "id": 607,
              "type": "Object",
              "required": false,
              "desc": "会员等级情况"
            }
          ],
          "id": 607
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

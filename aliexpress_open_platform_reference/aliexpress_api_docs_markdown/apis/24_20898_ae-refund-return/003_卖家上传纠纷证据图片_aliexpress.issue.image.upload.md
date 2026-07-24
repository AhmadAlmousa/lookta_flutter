# 卖家上传纠纷证据图片

- Category: AE-Refund&return (20898)
- Path: `aliexpress.issue.image.upload`
- Method: `GET/POST`
- Doc ID: `494`
- Latest update: 2022-03-29 19:40:42
- View count at download: 3504
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20898&path=aliexpress.issue.image.upload&methodType=GET%2FPOST

## Description

卖家上传纠纷证据图片(JPG,JPEG,PNG格式,2M大小)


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
| buyer_login_id | String | Yes | 买家登录帐号 |
| extension | String | Yes | 文件后缀名 |
| image_bytes | byte[] | No | 图片内容 字节流 |
| issue_id | Number | Yes | 纠纷id |


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result_object | Boolean | No | 返回成功失败标志 |


## Error Codes

| Code | Description | Solution |
| --- | --- | --- |
| 4004 | This dispute cannot be operated, please go to the dispute backend for operation! | This dispute cannot be handled here. Please proceed to the dispute management backend to operate it. |


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_issue_image_upload_response": {
 "result_object": "true"
 },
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
      "id": 4049935,
      "apiId": "301138",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "resultObject",
      "parentId": 4049932,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "java.lang.Boolean",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"返回成功失败标志\"}]"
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
      "demo": "tom",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4049927,
      "apiId": "301138",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "buyerLoginId",
      "parentId": 4049926,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"买家登录帐号\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "extension",
      "demo": "jpg",
      "required": true,
      "paramType": "String",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4049928,
      "apiId": "301138",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "extension",
      "parentId": 4049926,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.String",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"文件后缀名\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "4",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "image_bytes",
      "demo": "1",
      "required": false,
      "paramType": "byte[]",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4049929,
      "apiId": "301138",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "imageBytes",
      "parentId": 4049926,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "byte[]",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"图片内容 字节流\"}]"
    },
    {
      "serviceParamHttpType": "3",
      "serviceParamType": "1",
      "hitLog": false,
      "defaultValue": "",
      "previewDemo": "",
      "maxSize": "",
      "paramName": "issue_id",
      "demo": "123",
      "required": true,
      "paramType": "Number",
      "mappingValue": "",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [],
      "maxListSize": "",
      "id": 4049930,
      "apiId": "301138",
      "docVisible": false,
      "paramOrder": "0",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "1",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "issueId",
      "parentId": 4049926,
      "dataSecurityLevel": "C2",
      "serviceParamPath": "java.lang.Long",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"纠纷id\"}]"
    }
  ],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.issue.image.upload\");\nrequest.addApiParameter(\"buyer_login_id\", \"tom\");\nrequest.addApiParameter(\"extension\", \"jpg\");\nrequest.addFileParameter(\"image_bytes\",new FileItem(\"/Users/D ocuments/book.jpg\"));\nrequest.addApiParameter(\"issue_id\", \"123\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.issue.image.upload');\n$request->addApiParam('buyer_login_id','tom');\n$request->addApiParam('extension','jpg');\n$request->addFileParam('image_bytes',file_get_contents('./IopSdk.php'));\n$request->addApiParam('issue_id','123');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.issue.image.upload\");\nrequest.AddApiParameter(\"buyer_login_id\", \"tom\");\nrequest.AddApiParameter(\"extension\", \"jpg\");\nrequest.AddFileParameter(\"image_bytes\", new FileItem(\"./IopTest.exe\"));\nrequest.AddApiParameter(\"issue_id\", \"123\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.issue.image.upload')\nrequest.add_api_parameter(\"buyer_login_id\", \"tom\")\nrequest.add_api_parameter(\"extension\", \"jpg\")\nrequest.add_file_parameter(\"image_bytes\",\"./IopSdk.rb\")\nrequest.add_api_parameter(\"issue_id\", \"123\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.issue.image.upload')\nrequest.add_api_param('buyer_login_id', 'tom')\nrequest.add_api_param('extension', 'jpg')\nrequest.add_file_param('image_bytes',open('/Users/IopSdk.py').read())\nrequest.add_api_param('issue_id', '123')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.issue.image.upload' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814503967' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'buyer_login_id=tom' \\\n-d 'extension=jpg' \\\n-F 'image_bytes=@IopSdk.img' \\\n-d 'issue_id=123' \\\n",
      "lang": "CURL"
    }
  ],
  "id": 298,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_issue_image_upload_response\": {\n    \"result_object\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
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
    "id": 494,
    "lastModified": "2022-03-29 19:40:42",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 3504,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 494,
        "errorCodes": {
          "data": [
            {
              "codeDesc": "This dispute cannot be operated, please go to the dispute backend for operation!",
              "code": "4004",
              "data": [],
              "solution": "This dispute cannot be handled here. Please proceed to the dispute management backend to operate it.",
              "id": 300
            }
          ],
          "id": 300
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
          "id": 299
        },
        "title": "卖家上传纠纷证据图片",
        "path": "aliexpress.issue.image.upload",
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
                  "id": 4049935,
                  "apiId": "301138",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "resultObject",
                  "parentId": 4049932,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Boolean",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"返回成功失败标志\"}]"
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
                  "demo": "tom",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4049927,
                  "apiId": "301138",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "buyerLoginId",
                  "parentId": 4049926,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"买家登录帐号\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "extension",
                  "demo": "jpg",
                  "required": true,
                  "paramType": "String",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4049928,
                  "apiId": "301138",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "extension",
                  "parentId": 4049926,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"文件后缀名\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "4",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "image_bytes",
                  "demo": "1",
                  "required": false,
                  "paramType": "byte[]",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4049929,
                  "apiId": "301138",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "imageBytes",
                  "parentId": 4049926,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "byte[]",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"图片内容 字节流\"}]"
                },
                {
                  "serviceParamHttpType": "3",
                  "serviceParamType": "1",
                  "hitLog": false,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "issue_id",
                  "demo": "123",
                  "required": true,
                  "paramType": "Number",
                  "mappingValue": "",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4049930,
                  "apiId": "301138",
                  "docVisible": false,
                  "paramOrder": "0",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "1",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "issueId",
                  "parentId": 4049926,
                  "dataSecurityLevel": "C2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"纠纷id\"}]"
                }
              ],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.issue.image.upload\");\nrequest.addApiParameter(\"buyer_login_id\", \"tom\");\nrequest.addApiParameter(\"extension\", \"jpg\");\nrequest.addFileParameter(\"image_bytes\",new FileItem(\"/Users/D ocuments/book.jpg\"));\nrequest.addApiParameter(\"issue_id\", \"123\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.issue.image.upload');\n$request->addApiParam('buyer_login_id','tom');\n$request->addApiParam('extension','jpg');\n$request->addFileParam('image_bytes',file_get_contents('./IopSdk.php'));\n$request->addApiParam('issue_id','123');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.issue.image.upload\");\nrequest.AddApiParameter(\"buyer_login_id\", \"tom\");\nrequest.AddApiParameter(\"extension\", \"jpg\");\nrequest.AddFileParameter(\"image_bytes\", new FileItem(\"./IopTest.exe\"));\nrequest.AddApiParameter(\"issue_id\", \"123\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.issue.image.upload')\nrequest.add_api_parameter(\"buyer_login_id\", \"tom\")\nrequest.add_api_parameter(\"extension\", \"jpg\")\nrequest.add_file_parameter(\"image_bytes\",\"./IopSdk.rb\")\nrequest.add_api_parameter(\"issue_id\", \"123\")\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.issue.image.upload')\nrequest.add_api_param('buyer_login_id', 'tom')\nrequest.add_api_param('extension', 'jpg')\nrequest.add_file_param('image_bytes',open('/Users/IopSdk.py').read())\nrequest.add_api_param('issue_id', '123')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.issue.image.upload' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814503967' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' \\\n-d 'buyer_login_id=tom' \\\n-d 'extension=jpg' \\\n-F 'image_bytes=@IopSdk.img' \\\n-d 'issue_id=123' \\\n",
                  "lang": "CURL"
                }
              ],
              "id": 298,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_issue_image_upload_response\": {\n    \"result_object\": \"true\"\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result_object\": \"true\",\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 298
        },
        "endpointParams": {
          "data": [],
          "id": 299
        },
        "lastModified": "2022-03-29 19:40:42",
        "parameters": {
          "data": [
            {
              "treeId": 4049927,
              "data": [],
              "children": [],
              "name": "buyer_login_id",
              "id": 299,
              "type": "String",
              "required": true,
              "desc": "买家登录帐号"
            },
            {
              "treeId": 4049928,
              "data": [],
              "children": [],
              "name": "extension",
              "id": 299,
              "type": "String",
              "required": true,
              "desc": "文件后缀名"
            },
            {
              "treeId": 4049929,
              "data": [],
              "children": [],
              "name": "image_bytes",
              "id": 299,
              "type": "byte[]",
              "required": false,
              "desc": "图片内容 字节流"
            },
            {
              "treeId": 4049930,
              "data": [],
              "children": [],
              "name": "issue_id",
              "id": 299,
              "type": "Number",
              "required": true,
              "desc": "纠纷id"
            }
          ],
          "id": 299
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 3504,
        "desc": "卖家上传纠纷证据图片(JPG,JPEG,PNG格式,2M大小)",
        "outputParameters": {
          "data": [
            {
              "treeId": 4049935,
              "data": [],
              "children": [],
              "name": "result_object",
              "id": 705,
              "type": "Boolean",
              "required": false,
              "desc": "返回成功失败标志"
            }
          ],
          "id": 705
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

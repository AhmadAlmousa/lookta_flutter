# Get the current member's product grouping

- Category: AE-Product Management (20904)
- Path: `aliexpress.product.productgroups.get`
- Method: `GET/POST`
- Doc ID: `586`
- Latest update: 2022-04-01 18:03:53
- View count at download: 2634
- SDK download: https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_1782795618809_0_x204.zip
- API test tool: https://openservice.aliexpress.com/app/index.htm#/api/test
- Source: https://openservice.aliexpress.com/doc/api.htm#/api?cid=20904&path=aliexpress.product.productgroups.get&methodType=GET%2FPOST

## Description

Get the current member's product grouping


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

_None documented._


## Response Parameters

| Name | Type | Required | Description |
| --- | --- | --- | --- |
| result | Object | No | result |
| &nbsp;&nbsp;&nbsp;target_list | Object[] | No | Product Group Information |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;child_group_list | Object[] | No | subgroup list |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;group_name | String | No | subgroup name |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;group_id | Number | No | product subgroup id |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;group_name | String | No | group name |
| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;group_id | Number | No | group id |


## Error Codes

_None documented._


## Examples

### Example 1
- complexResponseCode: {
 "code": "0",
 "aliexpress_product_productgroups_get_response": {
 "result": {
 "target_list": [
 {
 "group_name": "test112fasdfds",
 "group_id": "262007001",
 "child_group_list": [
 {
 "group_name": "test112fasdfds",
 "group_id": "262007001"
 }
 ]
 }
 ]
 }
 },
 "request_id": "0ba2887315178178017221014"
}
- title: default demo example
- responseCode: {
 "result": {
 "target_list": [
 {
 "group_name": "test112fasdfds",
 "group_id": "262007001",
 "child_group_list": [
 {
 "group_name": "test112fasdfds",
 "group_id": "262007001"
 }
 ]
 }
 ]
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
      "demo": "0",
      "required": false,
      "paramType": "4",
      "mappingValue": "result",
      "minValue": null,
      "dataMaskUrl": "",
      "enumValue": "",
      "children": [
        {
          "serviceParamHttpType": "",
          "serviceParamType": "3",
          "hitLog": null,
          "defaultValue": "",
          "previewDemo": "",
          "maxSize": "",
          "paramName": "target_list",
          "demo": "[{\"groupId\":262007001,\"groupName\":\"test112fasdfds\",\"childGroup\":[{\"groupId\":500052004,\"groupName\":\"twrewerw\"},{\"groupId\":503693012,\"groupName\":\"111\"}]},{\"groupId\":500052002,\"groupName\":\"tseqrsdsd\",\"childGroup\":[{\"groupId\":500052008,\"groupName\":\"asfasdfs\"},{\"groupId\":503014044,\"groupName\":\"ssss\"}]},{\"groupId\":262007004,\"groupName\":\"sfdasdfasdffasdfasd\"},{\"groupId\":503212001,\"groupName\":\"macbook pro\",\"childGroup\":[{\"groupId\":503014043,\"groupName\":\"macbook air\"}]},{\"groupId\":1000000005004,\"groupName\":\"imac\"},{\"groupId\":1000000006001,\"groupName\":\"test group name\"}]",
          "required": false,
          "paramType": "9",
          "mappingValue": "result->target_list",
          "minValue": null,
          "dataMaskUrl": "",
          "enumValue": "",
          "children": [
            {
              "serviceParamHttpType": "",
              "serviceParamType": "3",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "child_group_list",
              "demo": "[{\"groupId\":500052004,\"groupName\":\"twrewerw\"},{\"groupId\":503693012,\"groupName\":\"111\"}]",
              "required": false,
              "paramType": "9",
              "mappingValue": "result->target_list->child_group_list",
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
                  "paramName": "group_name",
                  "demo": "test112fasdfds",
                  "required": false,
                  "paramType": "1",
                  "mappingValue": "result->target_list->child_group_list->group_name",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050948,
                  "apiId": "301168",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "groupName",
                  "parentId": 4050947,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.String",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"子分组名称\"},{\"en_US\":\"subgroup name\"}]"
                },
                {
                  "serviceParamHttpType": "",
                  "serviceParamType": "1",
                  "hitLog": null,
                  "defaultValue": "",
                  "previewDemo": "",
                  "maxSize": "",
                  "paramName": "group_id",
                  "demo": "262007001",
                  "required": false,
                  "paramType": "2",
                  "mappingValue": "result->target_list->child_group_list->group_id",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [],
                  "maxListSize": "",
                  "id": 4050949,
                  "apiId": "301168",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "groupId",
                  "parentId": 4050947,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "java.lang.Long",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"产品子分组id\"},{\"en_US\":\"product subgroup id\"}]"
                }
              ],
              "maxListSize": "",
              "id": 4050947,
              "apiId": "301168",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "childGroup",
              "parentId": 4050946,
              "dataSecurityLevel": "s2",
              "serviceParamPath": "java.util.List<com.aliexpress.icopenapi.productgroup.domain.AeopAEProductChildGroup>",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"子分组列表\"},{\"en_US\":\"subgroup list\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "group_name",
              "demo": "test112fasdfds",
              "required": false,
              "paramType": "1",
              "mappingValue": "result->target_list->group_name",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4050950,
              "apiId": "301168",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "groupName",
              "parentId": 4050946,
              "dataSecurityLevel": "s2",
              "serviceParamPath": "java.lang.String",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"分组名称\"},{\"en_US\":\"group name\"}]"
            },
            {
              "serviceParamHttpType": "",
              "serviceParamType": "1",
              "hitLog": null,
              "defaultValue": "",
              "previewDemo": "",
              "maxSize": "",
              "paramName": "group_id",
              "demo": "262007001",
              "required": false,
              "paramType": "2",
              "mappingValue": "result->target_list->group_id",
              "minValue": null,
              "dataMaskUrl": "",
              "enumValue": "",
              "children": [],
              "maxListSize": "",
              "id": 4050951,
              "apiId": "301168",
              "docVisible": false,
              "paramOrder": "100",
              "moreLimit": "",
              "maxValue": null,
              "paramFrom": "2",
              "sensitiveDataTag": "",
              "maskField": "",
              "serviceParamName": "groupId",
              "parentId": 4050946,
              "dataSecurityLevel": "s2",
              "serviceParamPath": "java.lang.Long",
              "mappingType": "1",
              "regexExpression": "",
              "constantValue": "",
              "desc": "[{\"zh_CN\":\"产品分组id\"},{\"en_US\":\"group id\"}]"
            }
          ],
          "maxListSize": "",
          "id": 4050946,
          "apiId": "301168",
          "docVisible": false,
          "paramOrder": "100",
          "moreLimit": "",
          "maxValue": null,
          "paramFrom": "2",
          "sensitiveDataTag": "",
          "maskField": "",
          "serviceParamName": "target",
          "parentId": 4050942,
          "dataSecurityLevel": "s2",
          "serviceParamPath": "java.util.List<com.aliexpress.icopenapi.productgroup.domain.AeopAEProductTreeGroup>",
          "mappingType": "1",
          "regexExpression": "",
          "constantValue": "",
          "desc": "[{\"zh_CN\":\"产品分组信息\"},{\"en_US\":\"Product Group Information\"}]"
        }
      ],
      "maxListSize": "",
      "id": 4050942,
      "apiId": "301168",
      "docVisible": false,
      "paramOrder": "100",
      "moreLimit": "",
      "maxValue": null,
      "paramFrom": "2",
      "sensitiveDataTag": "",
      "maskField": "",
      "serviceParamName": "",
      "parentId": 0,
      "dataSecurityLevel": "s2",
      "serviceParamPath": "com.aliexpress.icopenapi.resultdto.AeopResultDTO",
      "mappingType": "1",
      "regexExpression": "",
      "constantValue": "",
      "desc": "[{\"zh_CN\":\"result\"},{\"en_US\":\"result\"}]"
    }
  ],
  "input": [],
  "data": [],
  "requestCodes": [
    {
      "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.product.productgroups.get\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
      "lang": "JAVA"
    },
    {
      "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.product.productgroups.get');\nvar_dump($c->execute($request, $accessToken));\n",
      "lang": "PHP"
    },
    {
      "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.product.productgroups.get\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
      "lang": ".NET"
    },
    {
      "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.product.productgroups.get')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
      "lang": "RUBY"
    },
    {
      "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.product.productgroups.get')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
      "lang": "PYTHON"
    },
    {
      "code": "curl -X POST url + 'aliexpress.product.productgroups.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814572222' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
      "lang": "CURL"
    }
  ],
  "id": 337,
  "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_product_productgroups_get_response\": {\n    \"result\": {\n      \"target_list\": [\n        {\n          \"group_name\": \"test112fasdfds\",\n          \"group_id\": \"262007001\",\n          \"child_group_list\": [\n            {\n              \"group_name\": \"test112fasdfds\",\n              \"group_id\": \"262007001\"\n            }\n          ]\n        }\n      ]\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
  "title": "default demo example",
  "content": "",
  "responseCode": "{\n  \"result\": {\n    \"target_list\": [\n      {\n        \"group_name\": \"test112fasdfds\",\n        \"group_id\": \"262007001\",\n        \"child_group_list\": [\n          {\n            \"group_name\": \"test112fasdfds\",\n            \"group_id\": \"262007001\"\n          }\n        ]\n      }\n    ]\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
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
    "id": 586,
    "lastModified": "2022-04-01 18:03:53",
    "testToolLink": "https://openservice.aliexpress.com/app/index.htm#/api/test",
    "viewCount": 2634,
    "authType": 1,
    "apiList": [
      {
        "chargeable": false,
        "method": "GET/POST",
        "docId": 586,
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
          "id": 338
        },
        "title": "Get the current member's product grouping",
        "path": "aliexpress.product.productgroups.get",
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
                  "demo": "0",
                  "required": false,
                  "paramType": "4",
                  "mappingValue": "result",
                  "minValue": null,
                  "dataMaskUrl": "",
                  "enumValue": "",
                  "children": [
                    {
                      "serviceParamHttpType": "",
                      "serviceParamType": "3",
                      "hitLog": null,
                      "defaultValue": "",
                      "previewDemo": "",
                      "maxSize": "",
                      "paramName": "target_list",
                      "demo": "[{\"groupId\":262007001,\"groupName\":\"test112fasdfds\",\"childGroup\":[{\"groupId\":500052004,\"groupName\":\"twrewerw\"},{\"groupId\":503693012,\"groupName\":\"111\"}]},{\"groupId\":500052002,\"groupName\":\"tseqrsdsd\",\"childGroup\":[{\"groupId\":500052008,\"groupName\":\"asfasdfs\"},{\"groupId\":503014044,\"groupName\":\"ssss\"}]},{\"groupId\":262007004,\"groupName\":\"sfdasdfasdffasdfasd\"},{\"groupId\":503212001,\"groupName\":\"macbook pro\",\"childGroup\":[{\"groupId\":503014043,\"groupName\":\"macbook air\"}]},{\"groupId\":1000000005004,\"groupName\":\"imac\"},{\"groupId\":1000000006001,\"groupName\":\"test group name\"}]",
                      "required": false,
                      "paramType": "9",
                      "mappingValue": "result->target_list",
                      "minValue": null,
                      "dataMaskUrl": "",
                      "enumValue": "",
                      "children": [
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "3",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "child_group_list",
                          "demo": "[{\"groupId\":500052004,\"groupName\":\"twrewerw\"},{\"groupId\":503693012,\"groupName\":\"111\"}]",
                          "required": false,
                          "paramType": "9",
                          "mappingValue": "result->target_list->child_group_list",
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
                              "paramName": "group_name",
                              "demo": "test112fasdfds",
                              "required": false,
                              "paramType": "1",
                              "mappingValue": "result->target_list->child_group_list->group_name",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4050948,
                              "apiId": "301168",
                              "docVisible": false,
                              "paramOrder": "100",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "groupName",
                              "parentId": 4050947,
                              "dataSecurityLevel": "s2",
                              "serviceParamPath": "java.lang.String",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"子分组名称\"},{\"en_US\":\"subgroup name\"}]"
                            },
                            {
                              "serviceParamHttpType": "",
                              "serviceParamType": "1",
                              "hitLog": null,
                              "defaultValue": "",
                              "previewDemo": "",
                              "maxSize": "",
                              "paramName": "group_id",
                              "demo": "262007001",
                              "required": false,
                              "paramType": "2",
                              "mappingValue": "result->target_list->child_group_list->group_id",
                              "minValue": null,
                              "dataMaskUrl": "",
                              "enumValue": "",
                              "children": [],
                              "maxListSize": "",
                              "id": 4050949,
                              "apiId": "301168",
                              "docVisible": false,
                              "paramOrder": "100",
                              "moreLimit": "",
                              "maxValue": null,
                              "paramFrom": "2",
                              "sensitiveDataTag": "",
                              "maskField": "",
                              "serviceParamName": "groupId",
                              "parentId": 4050947,
                              "dataSecurityLevel": "s2",
                              "serviceParamPath": "java.lang.Long",
                              "mappingType": "1",
                              "regexExpression": "",
                              "constantValue": "",
                              "desc": "[{\"zh_CN\":\"产品子分组id\"},{\"en_US\":\"product subgroup id\"}]"
                            }
                          ],
                          "maxListSize": "",
                          "id": 4050947,
                          "apiId": "301168",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "childGroup",
                          "parentId": 4050946,
                          "dataSecurityLevel": "s2",
                          "serviceParamPath": "java.util.List<com.aliexpress.icopenapi.productgroup.domain.AeopAEProductChildGroup>",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"子分组列表\"},{\"en_US\":\"subgroup list\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "group_name",
                          "demo": "test112fasdfds",
                          "required": false,
                          "paramType": "1",
                          "mappingValue": "result->target_list->group_name",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4050950,
                          "apiId": "301168",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "groupName",
                          "parentId": 4050946,
                          "dataSecurityLevel": "s2",
                          "serviceParamPath": "java.lang.String",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"分组名称\"},{\"en_US\":\"group name\"}]"
                        },
                        {
                          "serviceParamHttpType": "",
                          "serviceParamType": "1",
                          "hitLog": null,
                          "defaultValue": "",
                          "previewDemo": "",
                          "maxSize": "",
                          "paramName": "group_id",
                          "demo": "262007001",
                          "required": false,
                          "paramType": "2",
                          "mappingValue": "result->target_list->group_id",
                          "minValue": null,
                          "dataMaskUrl": "",
                          "enumValue": "",
                          "children": [],
                          "maxListSize": "",
                          "id": 4050951,
                          "apiId": "301168",
                          "docVisible": false,
                          "paramOrder": "100",
                          "moreLimit": "",
                          "maxValue": null,
                          "paramFrom": "2",
                          "sensitiveDataTag": "",
                          "maskField": "",
                          "serviceParamName": "groupId",
                          "parentId": 4050946,
                          "dataSecurityLevel": "s2",
                          "serviceParamPath": "java.lang.Long",
                          "mappingType": "1",
                          "regexExpression": "",
                          "constantValue": "",
                          "desc": "[{\"zh_CN\":\"产品分组id\"},{\"en_US\":\"group id\"}]"
                        }
                      ],
                      "maxListSize": "",
                      "id": 4050946,
                      "apiId": "301168",
                      "docVisible": false,
                      "paramOrder": "100",
                      "moreLimit": "",
                      "maxValue": null,
                      "paramFrom": "2",
                      "sensitiveDataTag": "",
                      "maskField": "",
                      "serviceParamName": "target",
                      "parentId": 4050942,
                      "dataSecurityLevel": "s2",
                      "serviceParamPath": "java.util.List<com.aliexpress.icopenapi.productgroup.domain.AeopAEProductTreeGroup>",
                      "mappingType": "1",
                      "regexExpression": "",
                      "constantValue": "",
                      "desc": "[{\"zh_CN\":\"产品分组信息\"},{\"en_US\":\"Product Group Information\"}]"
                    }
                  ],
                  "maxListSize": "",
                  "id": 4050942,
                  "apiId": "301168",
                  "docVisible": false,
                  "paramOrder": "100",
                  "moreLimit": "",
                  "maxValue": null,
                  "paramFrom": "2",
                  "sensitiveDataTag": "",
                  "maskField": "",
                  "serviceParamName": "",
                  "parentId": 0,
                  "dataSecurityLevel": "s2",
                  "serviceParamPath": "com.aliexpress.icopenapi.resultdto.AeopResultDTO",
                  "mappingType": "1",
                  "regexExpression": "",
                  "constantValue": "",
                  "desc": "[{\"zh_CN\":\"result\"},{\"en_US\":\"result\"}]"
                }
              ],
              "input": [],
              "data": [],
              "requestCodes": [
                {
                  "code": "IopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.setApiName(\"aliexpress.product.productgroups.get\");\nIopResponse response = client.execute(request, accessToken, Protocol.TOP);\nSystem.out.println(response.getBody());\nThread.sleep(10);\n",
                  "lang": "JAVA"
                },
                {
                  "code": "$c = new IopClient(url,appkey,appSecret);\n$request = new IopRequest('aliexpress.product.productgroups.get');\nvar_dump($c->execute($request, $accessToken));\n",
                  "lang": "PHP"
                },
                {
                  "code": "IIopClient client = new IopClient(url, appkey, appSecret);\nIopRequest request = new IopRequest();\nrequest.SetApiName(\"aliexpress.product.productgroups.get\");\nIopResponse response = client.Execute(request, accessToken);\nConsole.WriteLine(response.IsError());\nConsole.WriteLine(response.Body);\n",
                  "lang": ".NET"
                },
                {
                  "code": "client = IopApiClient::Client.new(url, appkey, appSecret)\nrequest = IopApiClient::Request.new('aliexpress.product.productgroups.get')\nresponse = client.execute(request, accessToken)\nputs response.success?\nputs response.body\n",
                  "lang": "RUBY"
                },
                {
                  "code": "client = iop.IopClient(url, appkey ,appSecret)\nrequest = iop.IopRequest('aliexpress.product.productgroups.get')\nresponse = client.execute(request, access_token)\nprint(response.type)\nprint(response.body)\n",
                  "lang": "PYTHON"
                },
                {
                  "code": "curl -X POST url + 'aliexpress.product.productgroups.get' \\\n-H 'Content-Type:application/x-www-form-urlencoded;charset=utf-8' \\\n-d 'app_key=12345678' \\\n-d 'timestamp=1782814572222' \\\n-d 'access_token=37c66819338b4562e17675b8c5c4dbd0' \\\n-d 'sign_method=sha256' \\\n-d 'sign=D13F2A03BE94D9AAE9F933FFA7B13E0A5AD84A3DAEBC62A458A3C382EC2E91EC' ",
                  "lang": "CURL"
                }
              ],
              "id": 337,
              "complexResponseCode": "{\n  \"code\": \"0\",\n  \"aliexpress_product_productgroups_get_response\": {\n    \"result\": {\n      \"target_list\": [\n        {\n          \"group_name\": \"test112fasdfds\",\n          \"group_id\": \"262007001\",\n          \"child_group_list\": [\n            {\n              \"group_name\": \"test112fasdfds\",\n              \"group_id\": \"262007001\"\n            }\n          ]\n        }\n      ]\n    }\n  },\n  \"request_id\": \"0ba2887315178178017221014\"\n}",
              "title": "default demo example",
              "content": "",
              "responseCode": "{\n  \"result\": {\n    \"target_list\": [\n      {\n        \"group_name\": \"test112fasdfds\",\n        \"group_id\": \"262007001\",\n        \"child_group_list\": [\n          {\n            \"group_name\": \"test112fasdfds\",\n            \"group_id\": \"262007001\"\n          }\n        ]\n      }\n    ]\n  },\n  \"code\": \"0\",\n  \"request_id\": \"0ba2887315178178017221014\"\n}"
            }
          ],
          "id": 337
        },
        "endpointParams": {
          "data": [],
          "id": 338
        },
        "lastModified": "2022-04-01 18:03:53",
        "parameters": {
          "data": [],
          "id": null
        },
        "introduction": {
          "data": [],
          "id": null
        },
        "views": 2634,
        "desc": "Get the current member's product grouping",
        "outputParameters": {
          "data": [
            {
              "treeId": 4050942,
              "data": [],
              "children": [
                {
                  "treeId": 4050946,
                  "data": [],
                  "children": [
                    {
                      "treeId": 4050947,
                      "data": [],
                      "children": [
                        {
                          "treeId": 4050948,
                          "data": [],
                          "children": [],
                          "name": "group_name",
                          "id": 558,
                          "type": "String",
                          "required": false,
                          "desc": "subgroup name"
                        },
                        {
                          "treeId": 4050949,
                          "data": [],
                          "children": [],
                          "name": "group_id",
                          "id": 558,
                          "type": "Number",
                          "required": false,
                          "desc": "product subgroup id"
                        }
                      ],
                      "name": "child_group_list",
                      "id": 558,
                      "type": "Object[]",
                      "required": false,
                      "desc": "subgroup list"
                    },
                    {
                      "treeId": 4050950,
                      "data": [],
                      "children": [],
                      "name": "group_name",
                      "id": 558,
                      "type": "String",
                      "required": false,
                      "desc": "group name"
                    },
                    {
                      "treeId": 4050951,
                      "data": [],
                      "children": [],
                      "name": "group_id",
                      "id": 558,
                      "type": "Number",
                      "required": false,
                      "desc": "group id"
                    }
                  ],
                  "name": "target_list",
                  "id": 558,
                  "type": "Object[]",
                  "required": false,
                  "desc": "Product Group Information"
                }
              ],
              "name": "result",
              "id": 558,
              "type": "Object",
              "required": false,
              "desc": "result"
            }
          ],
          "id": 558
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

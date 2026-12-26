import json
from pathlib import Path

template = json.loads(Path("template/original.json").read_text())
resources = template["Resources"]

targets = [
    "ApplicationLoadBalancer",
    "ALBListener",
    "ALBTargetGroup",
    "LoadBalancerSecurityGroup",
    "WebSG",
    "AutoScalingGroup",
    "PublicRoute",
    "PrivateRouteTable",
    "LaunchTemplate"
]

for name in targets:
    print("\n" + "=" * 50)
    print(name)
    print("=" * 50)

    properties = resources.get(name, {}).get("Properties", {})

    if name == "LaunchTemplate":
        data = properties.get("LaunchTemplateData", {})
        properties = {
            key: value for key, value in data.items()
            if key != "UserData"
        }

    print(json.dumps(properties, indent=2))

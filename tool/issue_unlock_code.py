# -*- coding: utf-8 -*-
"""
中国直接配布APK用のオフライン解除コード（RB-XXXX-XXXX-XXXX）を発行するスクリプト。
コーチ・モニター向けの無料配布や、WeChat 等での手動決済時に使います。

使い方:
  python tool/issue_unlock_code.py                # ランダムな1個を発行
  python tool/issue_unlock_code.py -n 5           # 5個まとめて発行
  python tool/issue_unlock_code.py --seed cs_test_123  # 注文IDから同じコードを再現

秘密鍵（UNLOCK_SECRET）は、環境変数 UNLOCK_SECRET または
runbike_app/china_direct_secret.env の UNLOCK_SECRET=... から自動読み込みします。
"""
import argparse
import hashlib
import hmac
import os
import secrets
import sys

ALPHABET = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ'


def load_secret() -> str:
    env_val = os.environ.get('UNLOCK_SECRET', '').strip()
    if env_val:
        return env_val
    env_file = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'china_direct_secret.env')
    if os.path.exists(env_file):
        with open(env_file, 'r', encoding='utf-8-sig') as f:
            for line in f:
                line = line.strip()
                if line.startswith('UNLOCK_SECRET='):
                    return line.split('=', 1)[1].strip()
    sys.exit(
        'エラー: UNLOCK_SECRET が見つかりません。\n'
        'runbike_app/china_direct_secret.env に UNLOCK_SECRET=... を書くか、\n'
        '環境変数 UNLOCK_SECRET を設定してください。'
    )


def compute_mac(secret: str, id4: str) -> str:
    digest = hmac.new(secret.encode('utf-8'), f'RB1:{id4}'.encode('utf-8'), hashlib.sha256).digest()
    acc = int.from_bytes(digest[:5], 'big')
    return ''.join(ALPHABET[(acc >> (i * 5)) & 0x1F] for i in range(7, -1, -1))


def generate_from_seed(secret: str, seed: str) -> str:
    digest = hmac.new(secret.encode('utf-8'), f'ID:{seed}'.encode('utf-8'), hashlib.sha256).digest()
    top20 = ((digest[0] << 16) | (digest[1] << 8) | digest[2]) >> 4
    id4 = ''.join(ALPHABET[(top20 >> (i * 5)) & 0x1F] for i in range(3, -1, -1))
    mac8 = compute_mac(secret, id4)
    return f'RB-{id4}-{mac8[:4]}-{mac8[4:]}'


def generate_random(secret: str) -> str:
    id4 = ''.join(secrets.choice(ALPHABET) for _ in range(4))
    mac8 = compute_mac(secret, id4)
    return f'RB-{id4}-{mac8[:4]}-{mac8[4:]}'


def main():
    parser = argparse.ArgumentParser(description='中国直接配布APK用の解除コードを発行します')
    parser.add_argument('-n', '--count', type=int, default=1, help='発行する個数（デフォルト: 1）')
    parser.add_argument('--seed', type=str, default=None, help='任意の種（注文ID等）から決定論的に生成')
    args = parser.parse_args()

    secret = load_secret()
    if args.seed:
        print(generate_from_seed(secret, args.seed))
    else:
        for _ in range(max(1, args.count)):
            print(generate_random(secret))


if __name__ == '__main__':
    main()

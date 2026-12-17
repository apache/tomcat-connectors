#!/bin/bash
# Licensed to the Apache Software Foundation (ASF) under one or more
# contributor license agreements.  See the NOTICE file distributed with
# this work for additional information regarding copyright ownership.
# The ASF licenses this file to You under the Apache License, Version 2.0
# (the "License"); you may not use this file except in compliance with
# the License.  You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

gpgopts="-ba"
for o
do
    case "$o" in
    *=*) a=`echo "$o" | sed 's/^[-_a-zA-Z0-9]*=//'`
     ;;
    *) a=''
     ;;
    esac
    case "$o" in
        --default-key=*  )
            gpgopts="$gpgopts --default-key $a"
            shift
        ;;
        * )
            break
        ;;
    esac
done

# Locate a tool to create the SHA-512 checksums. Do not continue without one.
if command -v sha512sum >/dev/null 2>&1; then
    SHA512SUM="sha512sum"
elif command -v shasum >/dev/null 2>&1; then
    SHA512SUM="shasum -a 512"
else
    echo "Neither sha512sum nor shasum found. Unable to create checksums." >&2
    exit 1
fi

for o
do
    echo "Signing $o"
    if ! gpg $gpgopts $o; then
        echo "Signing $o failed." >&2
        exit 1
    fi
    if ! gpg --verify $o.asc $o; then
        echo "Verifying the signature of $o failed." >&2
        exit 1
    fi
    if ! $SHA512SUM --binary $o > $o.sha512; then
        echo "Creating the checksum for $o failed." >&2
        exit 1
    fi
    if ! $SHA512SUM --check $o.sha512; then
        echo "Verifying the checksum for $o failed." >&2
        exit 1
    fi
done

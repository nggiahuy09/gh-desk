package com.gh.deck.ping

import com.gh.deck.pigeon.PingApi

class PingApiImpl : PingApi {
    override fun ping(): String = "pong"
}

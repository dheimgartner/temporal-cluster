import asyncio
import os
from temporalio.client import Client
from temporalio.worker import Worker
from temporalio import workflow

from hello_world.workflows import SayHelloWorkflow
from hello_world.activities import greet

async def main() -> None:
    client = await Client.connect(os.getenv("TEMPORAL_ADDRESS", "localhost:7233"))
    worker = Worker(
        client,
        task_queue="my-task-queue",
        workflows=[SayHelloWorkflow],
        activities=[greet],
    )
    print ("Worker started")
    await worker.run()

if __name__ == "__main__":
    asyncio.run(main())
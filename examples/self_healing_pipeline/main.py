import asyncio
import json
import os
import shutil
import subprocess
from typing import List, Dict, Any

from pydantic_ai import Agent
from pydantic_ai.mcp import MCPServerStdio, StdioServerParameters

class SelfHealingPipeline:
    def __init__(self):
        self.project_dir = os.getcwd()
        self.run_results_path = os.path.join(self.project_dir, "target", "run_results.json")

        # Ensure we have the environment variables set for dbt-mcp
        if "DBT_PROJECT_DIR" not in os.environ:
            os.environ["DBT_PROJECT_DIR"] = self.project_dir
        if "DBT_PATH" not in os.environ:
            # Try to find dbt path
            dbt_path = shutil.which("dbt")
            if dbt_path:
                os.environ["DBT_PATH"] = dbt_path
            else:
                print("Warning: Could not find dbt executable automatically.")

    def run_dbt_test(self):
        """Runs dbt test and ignores the exit code (since failures are expected)."""
        print("Running dbt test...")
        # We assume dbt is installed and available in the path
        subprocess.run(["dbt", "test"], capture_output=True, text=True)
        # We don't check return code because we expect potential failures

    def parse_failures(self) -> List[Dict[str, Any]]:
        """Parses target/run_results.json to find failed tests."""
        if not os.path.exists(self.run_results_path):
            print(f"Error: {self.run_results_path} not found.")
            return []

        with open(self.run_results_path, "r") as f:
            results = json.load(f)

        failures = []
        for result in results.get("results", []):
            if result.get("status") in ["fail", "error"]:
                failures.append({
                    "unique_id": result.get("unique_id"),
                    "message": result.get("message"),
                    "status": result.get("status")
                })
        return failures

    async def heal_failures(self, failures: List[Dict[str, Any]]):
        """Initializes the agent and asks for fixes for each failure."""
        if not failures:
            print("No failures found. Pipeline is healthy.")
            return

        print(f"Found {len(failures)} failures. initializing agent...")

        # Check API Key (using Gemini as example, but PydanticAI supports OpenAI too)
        if not os.environ.get("GEMINI_API_KEY"):
             print("Missing GEMINI_API_KEY environment variable. Please set it to use the agent.")
             # We return here to avoid crashing if key is missing,
             # allowing the user to see the failures at least.
             return

        # Setup MCP Server connection
        # We assume dbt-mcp is installed in the environment.
        server_params = StdioServerParameters(
            command="dbt-mcp",
            args=[],
            env=os.environ.copy(),
        )

        mcp_server = MCPServerStdio(server_params)

        # Initialize PydanticAI Agent
        # We use 'google-gla:gemini-1.5-flash' or similar.
        # The user's example used 'google:gemini-1.5-flash'.
        # PydanticAI auto-detects provider from model name usually.
        agent = Agent(
            "google:gemini-1.5-flash",
            system_prompt="""You are an expert dbt engineer. Your goal is to fix dbt test failures.
            You have access to dbt tools to inspect models, sources, and run queries.
            When provided with a test failure, investigate the cause by checking the model definition, the data, and the test definition.
            Then suggest a SQL fix or a YAML metadata fix.
            Provide the specific code changes needed.""",
            toolsets=[mcp_server],
        )

        for failure in failures:
            print(f"\n--- Investigating failure: {failure['unique_id']} ---")
            prompt = f"""
            The dbt test '{failure['unique_id']}' failed with status '{failure['status']}'.
            Error message: {failure['message']}

            Please investigate the related model and test.
            1. Use tools to get details about the test and the model it refers to.
            2. Analyze why it might be failing.
            3. Suggest a fix for the SQL file or the YAML file.
            """

            print("Sending query to agent...")

            try:
                # We use a stream to get real-time feedback if possible, or just run.
                result = await agent.run(prompt)
                print(f"Agent Suggestion: {result.data}")

            except Exception as e:
                print(f"Error during agent execution: {e}")

async def main():
    pipeline = SelfHealingPipeline()
    # 1. Run dbt test
    pipeline.run_dbt_test()

    # 2. Parse failures
    failures = pipeline.parse_failures()

    # 3. Heal
    await pipeline.heal_failures(failures)

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        print("\nExiting.")
